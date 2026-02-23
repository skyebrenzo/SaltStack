
{% from 'common/env_vars.sls' import hostname,stype,domain,user,group %}
{% from 'mongodb_atlas/config.sls' import mongodb_atlas_active,mongodb_atlas_hosts,mongodb_atlas_username,mongodb_atlas_password,mongodb_atlas_replica_set %}

{% set mongo_exe = '/opt/mongo/bin/mongo' %}
{% set user = 'mongod' %}
{% set group = 'mongod' %}

{% if stype == 'mongodb_atlas_client' or 'mongodb_atlas_client' in stype %}

mongodb_atlas_add_streetlinx_starting:
  cmd.run:
    - name: echo "Starting..."

mongodb_atlas_add_streetlinx_app_bin:
  file.managed:
    - name: /data/bin/app_add_streetlinx.js
    - source: salt://mongo/files/app_add_streetlinx.js
    - mode: 644
    - makedirs: True
    - user: {{ user }}
    - group: {{ group }}

mongodb_atlas_add_streetlinx_test:
  cmd.run:
    - name: echo $({{ mongo_exe }} "mongodb://{{ mongodb_atlas_hosts }}/maestro?replicaSet={{ mongodb_atlas_replica_set }}" --ssl --sslAllowInvalidCertificates --authenticationDatabase admin --username {{ mongodb_atlas_username }} --password {{ mongodb_atlas_password }} --quiet --eval "db.isMaster().primary")

mongodb_atlas_add_streetlinx_app_run:
  cmd.run:
    - shell: /bin/bash
    - name: {{ mongo_exe }} "mongodb://{{ mongodb_atlas_hosts }}/maestro?replicaSet={{ mongodb_atlas_replica_set }}" --ssl --sslAllowInvalidCertificates --authenticationDatabase admin --username {{ mongodb_atlas_username }} --password {{ mongodb_atlas_password }} /data/bin/app_add_streetlinx.js
    - runas: {{ user }}
    - failhard: True    

mongodb_atlas_add_streetlinx_stopping:
  cmd.run:
    - name: echo stopping...

{% else %}

mongodb_atlas_add_streetlinx_mongo_not_in_stype:
  cmd.run:
    - name: echo "mongodb_atlas_client is not present in stype. Skipping instance."

{% endif %}