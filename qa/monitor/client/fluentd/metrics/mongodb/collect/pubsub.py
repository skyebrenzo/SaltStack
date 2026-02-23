"""Module with abstractions/wrappers for PubSub clients.
"""
import os

from google.cloud import pubsub
from google.oauth2 import service_account


class GoogleCloudPubSubClient(object):
    """Wrapper class around Google Cloud PubSub client."""

    _PUBSUB_CREDENTIALS_FILE = "performance_analytics_credentials.json"

    def __init__(self, project, topic):
        os.environ["GOOGLE_CLOUD_PROJECT"] = project
        credentials = service_account.Credentials.from_service_account_file(
            GoogleCloudPubSubClient._PUBSUB_CREDENTIALS_FILE)
        scoped_credentials = credentials.with_scopes(['https://www.googleapis.com/auth/pubsub'])
        self.client = pubsub.PublisherClient(credentials=scoped_credentials)
        self.topic = self.client.topic_path(project, topic)

    def publish(self, event):
        """
            Publishes event on the client's topic.

        :param event: String representation (JSON) for a certain event.
        :type event: str
        """
        self.client.publish(self.topic, event)
