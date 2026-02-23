{% from 'common/env_vars.sls' import stype %}

{% if stype == 'consul' or 'consul' in stype or stype == 'consul-server' or 'consul-server' in stype %}

consul:
  service.running:
    - enable: True

{% endif %}

