{% from 'common/env_vars.sls' import stype with context %}

{% if stype == 'collector' or 'collector' in stype %}

elk_logstash_start:
  service.running:
    - name: logstash
    - enable: False

{% endif %}
