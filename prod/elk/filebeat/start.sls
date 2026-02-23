{% from 'common/env_vars.sls' import stype with context %}

{% if stype == 'logstash' or 'logstash' in stype %}

elk_filebeat_start:
  service.running:
    - name: filebeat
    - enable: False

{% endif %}
