{% from 'common/env_vars.sls' import env,stype,pod_name with context %}
{% if 'logstash' in stype  %}
include:
  - monitor.client.fluentd.uninstall
  - elk.logstash.install
  - elk.kibana.uninstall
  {% if pod_name in ['sym-qa34-qa-chat-glb-1'] %}
  - elk.logstash-local.config
  {% else %}
  - elk.logstash.config
  {% endif %}
{% endif %}
