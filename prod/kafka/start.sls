{% from 'common/env_vars.sls' import stype with context %}

{% if stype == 'kafka' or 'kafka' in stype %}

kafka_start:
  service.running:
    - name: kafka
    - enable: False
    - full_restart: True

{% endif %}
