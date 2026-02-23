{% from 'common/env_vars.sls' import env,stype,pod_name with context %}


{% if 'logstash' in stype  %}
include:
  - monitor.client.fluentd.uninstall
  - elk.logstash.install
  - elk.logstash.config

{% endif %}
