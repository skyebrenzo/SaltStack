{% from 'common/env_vars.sls' import env,stype,pod_name with context %}

{% if 'log-collector' in stype  %}

include:
  - elk.collector.install
  - elk.collector.config
  - nginx.install
  - nginx.config_common
  - nginx.config_kibana
{% endif %}
