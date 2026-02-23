{% from 'common/env_vars.sls' import stype %}

{% if stype == 'kafka-manager' or 'kafka-manager' in stype %}

kafka-manager:
  service.running:
    - enable: False

{% endif %}
