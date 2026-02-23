{% from 'common/env_vars.sls' import stype %}

{% if stype == 'nginx' or 'nginx' in stype %}

include:
  - nginx.microservices.config
  - nginx.microservices.mt
  - nginx.microservices.wechat

{% endif %}

