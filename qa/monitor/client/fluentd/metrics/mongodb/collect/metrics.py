"""Module that defines all the metrics that should be collect from Mongo database
and its processors.
"""

import datetime
import json
import uuid

from . import LOGGER


class MetricType(object):
    """Defines metrics' types/names for Mongo DB queries."""
    TOTAL_ENTITLED_USERS = "total_users_and_{entitlement}"
    TOTAL_ACTIVE_ENTITLED_USERS = "total_active_users_and_{entitlement}"
    TOTAL_USERS = "users_total"
    TOTAL_ACTIVE_USERS = "active_end_users_total"
    TOTAL_ACTIVE_SERVICE_ACCOUNTS = "active_service_accounts_total"
    TOTAL_COMPANY_USERS = "users_count_by_company"


class _Metric(object):
    def __init__(self, metric_type, metric_value, metric_source):
        self.metric_type = metric_type
        self.metric_value = metric_value
        self.metric_source = metric_source

    def create_event(self):
        """
            Creates event to be published on PubSub.

        :return: Encoded string representation for event of collected metric.
        :rtype: str
        """
        event_message = self._create_event_message()
        plain_event = self._create_plain_event(event_message)
        return json.dumps(plain_event).encode('utf8')

    def _create_event_message(self):
        return {
            'timestamp': str(datetime.datetime.utcnow().isoformat()),
            'principal': 'kraken-analytics',
            'principalVersion': '1.1',
            'component': 'mongodb-metrics',
            'type': self.metric_type,
            'count': self.metric_value,
            'eventId': str(uuid.uuid4()),
        }

    def _create_plain_event(self, event_message):
        return {'jsonPayload': {
            'message': json.dumps(event_message),
            'customer': self.metric_source,
            'source': self.metric_source,
            'mFormat': 'json',
            "serviceContext": {'version': '1.0', 'service': 'kraken'}
        }, 'resource': {
            "labels": {'instance_id': '', 'project_id': '', 'region': ''},
            "type": ''
        }}


class _DetailedMetric(_Metric):
    def __init__(self, metric_type, metric_value, metric_source, metric_details):
        super(_DetailedMetric, self).__init__(metric_type, metric_value, metric_source)
        self.metric_details = metric_details

    def _create_event_message(self):
        event_message = super(_DetailedMetric, self)._create_event_message()
        event_message['details'] = self.metric_details
        return event_message


class BaseMetricProcessor(object):
    """Abstract representation for a metric processor."""

    def __init__(self, pubsub_client, metric_source, base_metric_type):
        self.pubsub_client = pubsub_client
        self.metric_source = metric_source
        self.base_metric_type = base_metric_type

    def process(self):
        """
            Retrieves metric from Mongo database and publishes its event to PubSub.
        """
        try:
            for event in self.retrieve_metric_events():
                LOGGER.debug("The following event is about to be published:\n%s\n", event)
                self.pubsub_client.publish(event)
            LOGGER.info('All metrics of type %s was published on PubSub for source %s\n',
                        self.base_metric_type, self.metric_source)
        except StandardError:
            LOGGER.exception("Failed to publish event for metric '%s'", self.base_metric_type)

    def retrieve_metric_events(self):
        """
            Retrieves metric(s) from source and builds its events.

        :return: PubSub events for the collected metrics.
        :rtype: list

        """
        raise NotImplementedError("Please implement this method")


class _BaseMongoMetricProcessor(BaseMetricProcessor):
    def __init__(self, pubsub_client, metric_source, base_metric_type, maestro_database):
        super(_BaseMongoMetricProcessor, self).__init__(
            pubsub_client, metric_source, base_metric_type)
        self.maestro_database = maestro_database

    def retrieve_metric_events(self):
        raise NotImplementedError("Please implement this method using maestro database")


class _TotalUsersMetricProcessor(_BaseMongoMetricProcessor):
    def __init__(self, pubsub_client, metric_source, maestro_database):
        super(_TotalUsersMetricProcessor, self).__init__(
            pubsub_client, metric_source, MetricType.TOTAL_USERS, maestro_database)

    def retrieve_metric_events(self):
        count = self.maestro_database.users.find({}).count()
        return [_Metric(self.base_metric_type, count, self.metric_source).create_event()]


class _TotalActiveUsersMetricProcessor(_BaseMongoMetricProcessor):
    def __init__(self, pubsub_client, metric_source, maestro_database):
        super(_TotalActiveUsersMetricProcessor, self).__init__(
            pubsub_client, metric_source, MetricType.TOTAL_ACTIVE_USERS, maestro_database)

    def retrieve_metric_events(self):
        count = self.maestro_database.users.find({"active": True, "person": True}).count()
        return [_Metric(self.base_metric_type, count, self.metric_source).create_event()]


class _TotalActiveServiceAccountsMetricProcessor(_BaseMongoMetricProcessor):
    def __init__(self, pubsub_client, metric_source, maestro_database):
        super(_TotalActiveServiceAccountsMetricProcessor, self).__init__(
            pubsub_client, metric_source,
            MetricType.TOTAL_ACTIVE_SERVICE_ACCOUNTS, maestro_database)

    def retrieve_metric_events(self):
        count = self.maestro_database.users.find({"active": True, "person": False}).count()
        return [_Metric(self.base_metric_type, count, self.metric_source).create_event()]


class _TotalCompanyUsersMetricProcessor(_BaseMongoMetricProcessor):
    def __init__(self, pubsub_client, metric_source, maestro_database):
        super(_TotalCompanyUsersMetricProcessor, self).__init__(
            pubsub_client, metric_source, MetricType.TOTAL_COMPANY_USERS, maestro_database)

    def retrieve_metric_events(self):
        events = []
        for row in self.maestro_database.users.aggregate(
                [{"$group": {"_id": "$company", "count": {"$sum": 1}}}]):
            count, company = row.get('count'), row.get('_id')
            metric = _DetailedMetric(self.base_metric_type, count, self.metric_source, company)
            events.append(metric.create_event())
        return events


class _BaseUserEntitlementMetricProcessor(_BaseMongoMetricProcessor):
    _USER_ENTITLEMENTS = [
        'callEnabled', 'isExternalIMEnabled', 'canShareFilesExternally', 'isScreenSharingEnabled',
        'isExternalRoomEnabled', 'sendFilesEnabled', 'isAudioVideoEnabled', 'canUseInternalAudio',
        'canUseInternalVideo', 'canProjectInternalScreenShare', 'canViewInternalScreenShare',
        'canCreateMultiLateralRoom', 'canJoinMultiLateralRoom']

    def retrieve_metric_events(self):
        events = []
        for entitlement in self._USER_ENTITLEMENTS:
            metric_type = self.base_metric_type.format(entitlement=entitlement)
            metric_count = self._retrieve_metric_count(entitlement)
            events.append(_Metric(metric_type, metric_count, self.metric_source).create_event())
        return events

    def _retrieve_metric_count(self, entitlement):
        raise NotImplementedError("Please implement this method using maestro database")


class _TotalEntitledUsersMetricProcessor(_BaseUserEntitlementMetricProcessor):
    def __init__(self, pubsub_client, metric_source, maestro_database):
        super(_TotalEntitledUsersMetricProcessor, self).__init__(
            pubsub_client, metric_source, MetricType.TOTAL_ENTITLED_USERS, maestro_database)

    def _retrieve_metric_count(self, entitlement):
        self.maestro_database.users.find(
            {"entitlement": {"$elemMatch": {"name": entitlement, "value": True}}}).count()


class _TotalActiveEntitledUsersMetricProcessor(_BaseUserEntitlementMetricProcessor):
    def __init__(self, pubsub_client, metric_source, maestro_database):
        super(_TotalActiveEntitledUsersMetricProcessor, self).__init__(
            pubsub_client, metric_source, MetricType.TOTAL_ACTIVE_ENTITLED_USERS, maestro_database)

    def _retrieve_metric_count(self, entitlement):
        self.maestro_database.users.find(
            {"active": True, "entitlement": {"$elemMatch": {"name": entitlement, "value": True}}}
        ).count()


class MetricProcessorFactory(object):
    """Creates the respective processor of each metric type."""
    _METRIC_TYPE_TO_PROCESSOR = {
        MetricType.TOTAL_ENTITLED_USERS: _TotalEntitledUsersMetricProcessor,
        MetricType.TOTAL_ACTIVE_ENTITLED_USERS: _TotalActiveEntitledUsersMetricProcessor,
        MetricType.TOTAL_USERS: _TotalUsersMetricProcessor,
        MetricType.TOTAL_ACTIVE_USERS: _TotalActiveUsersMetricProcessor,
        MetricType.TOTAL_ACTIVE_SERVICE_ACCOUNTS: _TotalActiveServiceAccountsMetricProcessor,
        MetricType.TOTAL_COMPANY_USERS: _TotalCompanyUsersMetricProcessor
    }

    @staticmethod
    def make_processor(metric_type, pubsub_client, metric_source, maestro_database):
        """
            Creates the processor for a given metric type.

        :param metric_type: A defined metric to be collected from database.
            See :class:`metrics.MetricType``.
        :type metric_type: str
        :param pubsub_client: PubSub client that should publish metric's events.
        :type pubsub_client: pubsub.GoogleCloudPubSubClient
        :param metric_source: Salt minion/machine where database is located.
        :type metric_source: str
        :param maestro_database: Client for Mongo DB
        :type maestro_database: pymongo.MongoReplicaSetClient
        :return: A processor instance for the given metric type (and its dependencies).
        :rtype: BaseMetricProcessor
        """
        processor = MetricProcessorFactory._METRIC_TYPE_TO_PROCESSOR[metric_type]
        return processor(pubsub_client, metric_source, maestro_database)
