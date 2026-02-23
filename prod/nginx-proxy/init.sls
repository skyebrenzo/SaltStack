{% from 'common/env_vars.sls' import stype %}

{% if 'nginx-proxy' in stype %}
include:
  - nginx-proxy.install
{% endif %}
