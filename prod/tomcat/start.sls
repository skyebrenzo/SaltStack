{% from 'common/env_vars.sls' import stype %}

{% if stype == 'tomcat' or 'tomcat' in stype %}

include:
  - monitor.client.sensu.utils.silence-5min
  - monitor.datadog.downtime_minion_5min

tomcat_start:
  service.running:
    - name: tomcat

{% endif %}
