{% from 'common/env_vars.sls' import stype %}
{% if 'logstash' in stype  %}

include:
  - elk.filebeat.install
  - elk.filebeat.config
  - elk.filebeat.reload
{% endif %}
