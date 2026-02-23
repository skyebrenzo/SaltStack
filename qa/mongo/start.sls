{% from 'common/env_vars.sls' import stype,hostname %}
{% from 'mongodb_atlas/config.sls' import mongodb_atlas_active,mongodb_atlas_client_minion %}

mongod_start_nop:
  test.nop

{% if mongodb_atlas_active == False and (stype == 'mongo' or 'mongo' in stype) %}

mongod_start:
  service.running:
    - name: mongod
    - enable: False

{% endif %}
