{% from 'common/env_vars.sls' import hostname,domain %}

{% set mongo_user = 'mongod' %}
{% set mongo_group = 'mongod' %}
{% set mongo_exe = '/opt/mongo/bin/mongo' %}

app_boot_fix_file_types_js:
  file.managed:
    - name: /data/utils/migration/fix_file_types.js
    - source: salt://pod/app_boot/files/fix_file_types.js
    - mode: 644
    - user: {{ mongo_user }}
    - group: {{ mongo_group }}

app_boot_fix_file_types:
  cmd.run:
    - name: {{ mongo_exe }} --ssl localhost:27017/maestro fix_file_types.js
    - runas: {{ mongo_user }}
    - cwd: /data/utils/migration
    - onlyif: |
        [ "{{ hostname }}.{{ domain }}:27017" == $({{ mongo_exe }} localhost:27017/maestro --ssl --quiet --eval "db.isMaster().primary") ] ||
        [ "{{ hostname }}:27017" == $({{ mongo_exe }} localhost:27017/maestro --ssl --quiet --eval "db.isMaster().primary") ]

