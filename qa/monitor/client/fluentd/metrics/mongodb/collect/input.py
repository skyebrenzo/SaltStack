"""Module to parse input that will be used to setup PubSub client.
"""

import argparse

from .metrics import MetricType


class InputParser(object):
    """Configures and parses package's arguments."""

    def __init__(self):
        self.parser = InputParser._make_parser()

    @classmethod
    def _make_parser(cls):
        parser = argparse.ArgumentParser(
            description="Collects metrics from salt pods' Mongo database and publishes them to the "
                        "defined PubSub. Usage example:  python -m collect users_total "
                        "-pp performance_analytics_gce_dev -pt global-logs-dev")
        parser.add_argument("metrics", metavar="metrics", nargs='+',
                            choices=[MetricType.TOTAL_USERS,
                                     MetricType.TOTAL_COMPANY_USERS,
                                     MetricType.TOTAL_ACTIVE_USERS,
                                     MetricType.TOTAL_ACTIVE_SERVICE_ACCOUNTS,
                                     MetricType.TOTAL_ENTITLED_USERS,
                                     MetricType.TOTAL_ACTIVE_ENTITLED_USERS],
                            help="List of metrics to be retrieved from Mongo Database")
        parser.add_argument("-pp", "--pubsub-project", metavar="pubsub-project", required=True,
                            help="[Required] Name of Google Cloud Project that hosts PubSub")
        parser.add_argument("-pt", "--pubsub-topic", metavar="pubsub-topic", required=True,
                            help="[Required] PubSub topic that will receive metrics events")
        parser.add_argument("-ckp", "--client-key-pattern", metavar="client-key-pattern",
                            required=False, default=".*", help="Regular expression to filter target clients")
        return parser

    def parse_args(self, args):
        """
            Parses user's input.
            Default usage: InputParser().parse_args(sys.argv[1:])


        :param args: List of metrics and PubSub project/topic.
            String "-h" or "--help" may also be provided in order to print help message.
        :type args: str
        :return: Parsed arguments
        :rtype: argparse.Namespace
        """
        return self.parser.parse_args(args)
