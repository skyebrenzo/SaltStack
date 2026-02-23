{% from 'integration-bridge/inc.sls' import ib_host %}

{% if ib_host %}
include:
  - monitor.client.sensu.utils.silence-1hr
  - monitor.datadog.downtime_minion_1h
  - integration-bridge.uninstall
  - integration-bridge
  - monitor.client.sensu.utils.unsilence
{% endif %}
