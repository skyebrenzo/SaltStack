{% from 'common/env_vars.sls' import stype %}

{% if stype == 'vault' or 'vault' in stype %}

vault:
  service.running:
    - enable: True

{% endif %}

