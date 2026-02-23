# Stackdriver Setup state
#   1) Install google-fluentd
#   2) Config Stackdriver and copy the config files
#   3) start/stop the google-fluentd service
#
# NOTE:
#   The states expect stackdriver private key to be placed in /srv/pillar/<dev|qa|uat|prod>/pods/pod_defaults.sls
#
# Usage:
# salt '<target_minion_name>' state.apply stackdriver saltenv=<dev/qa/uat/prod>
#
# Authors:
#   Srikanta Datta < srikanta.datta@symphony.com >
#
# Prereqs:
#  1) Ensure that all target minions including the ECS instances have "env" grains set.
#    salt '<target_minion_name>' grains.set env <dev/qa/uat/prod>
#  2) For ECS instances as target minions, ensure that stype of "docker" is set.
#    salt '<target_minion_name>' grains.append stype docker
####################################################################################################


include:
  - monitor.client.fluentd.install
  - monitor.client.fluentd.metrics.influxdb.config
  - monitor.client.fluentd.metrics.pubsub.analytics
  - monitor.client.fluentd.bi.config
  - monitor.client.fluentd.msg-trace.config
  - monitor.client.fluentd.config
  - monitor.client.fluentd.start
