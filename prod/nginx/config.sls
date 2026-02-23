{% from 'common/env_vars.sls' import stype %}

{% if stype == 'nginx' or 'nginx' in stype %}

include:
  - nginx.config_common

{% if stype == 'ensrapi' or 'ensrapi' in stype %}
  - nginx.config_ensrapi

{% else %}
  - nginx.config_webapps
  - nginx.microservices

{% endif %}

{% endif %}

