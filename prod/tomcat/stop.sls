{% from 'common/env_vars.sls' import stype with context %}

{% if stype == 'tomcat' or 'tomcat' in stype %}

include:
  - monitor.client.sensu.utils.silence-1hr
  - monitor.datadog.downtime_minion_1h

tomcat_stop:
  service.dead:
    - name: tomcat

{% endif %}
