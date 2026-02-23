{% from 'common/env_vars.sls' import env,stype with context %}

{% if 'logstash-infra' in stype  %}

include:
  - logstash-infra.config

{% endif %}
