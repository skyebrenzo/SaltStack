{% from 'common/env_vars.sls' import stype %}

{% if stype == 'nginx' or 'nginx' in stype %}

include:
  - nginx.remove_modules
  - nginx.install
  - nginx.config
  - nginx.start

{% endif %}

