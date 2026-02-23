"""Package's entry point. Creates execution that discovers salt minions and, for each one,
collects metrics from mongo database and publishes them to PubSub.
"""

import re
import sys

import salt.client
from pymongo import MongoReplicaSetClient

from . import LOGGER
from .input import InputParser
from .metrics import MetricProcessorFactory
from .pubsub import GoogleCloudPubSubClient


def _retrieve_maestro_database(salt_key):
    address = str(salt_key) + '.symphony.com'
    mongo_client = MongoReplicaSetClient(
        address, 27017, ssl=True, replicaSet='rs0', readPreference='primaryPreferred')
    return mongo_client.maestro


def _has_pod_information(maestro_db):
    return maestro_db.companyconfiguration.find({"configurationType": "podInfo"}).count() > 0


class _Execution(object):

    def __init__(self):
        args = InputParser().parse_args(sys.argv[1:])
        self.metrics = args.metrics
        self.client_key_pattern = args.client_key_pattern
        salt_client = salt.client.LocalClient()
        self.pubsub_client = GoogleCloudPubSubClient(args.pubsub_project, args.pubsub_topic)
        self.salt_pods = salt_client.cmd(
            'stype:mongo', 'grains.item', ['pod_name'], expr_form='grain')
        self.evaluated_clients = set()

    def run(self):
        """
            Evaluates each salt minion discovered, retrieving its metrics from
            Mongo and publishing them on PubSub.
        """
        LOGGER.info('Execution Started\n\n')
        for salt_key, grain in self.salt_pods.iteritems():
            client_key = salt_key.rsplit('-', 1)[0]
            if re.search(self.client_key_pattern, client_key):
                if client_key not in self.evaluated_clients:
                    self.evaluated_clients.add(client_key)
                    try:
                        LOGGER.info('Evaluating metrics for %s\n', client_key)
                        self._evaluate(salt_key, grain['pod_name'])
                    except Exception:
                        LOGGER.exception('Failed to retrieve metrics for %s\n', client_key)
            else:
                LOGGER.info('Ignoring client [%s] (no match for pattern [%s])\n',
                            client_key, self.client_key_pattern)
        LOGGER.info('Execution Ended\n\n')

    def _evaluate(self, salt_key, pod_name):
        maestro_database = _retrieve_maestro_database(salt_key)
        if _has_pod_information(maestro_database):
            self._process_metrics(pod_name, maestro_database)
        else:
            LOGGER.warn('Could not retrieve pod information for %s. '
                        'It will not be possible to recover its metrics.\n', salt_key)

    def _process_metrics(self, metric_source, maestro_database):
        for metric_type in self.metrics:
            processor = MetricProcessorFactory.make_processor(
                metric_type, self.pubsub_client, metric_source, maestro_database)
            processor.process()


if __name__ == '__main__':
    _Execution().run()
