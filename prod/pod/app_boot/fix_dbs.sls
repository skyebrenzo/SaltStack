{% from 'common/env_vars.sls' import hostname,domain %}

{% set hbase_user = 'hbase' %}
{% set hbase_group = 'hbase' %}
{% set hbase_exe = '/opt/hbase/bin/hbase' %}
{% set hbase_boot = salt['grains.get']('hbase_boot', 'False') %}

{% set mongo_user = 'mongod' %}
{% set mongo_group = 'mongod' %}
{% set mongo_exe = '/opt/mongo/bin/mongo' %}

app_boot_fix_mongo_sh:
  file.managed:
    - name: /data/utils/migration/fix_mongo.sh
    - source: salt://pod/app_boot/files/fix_mongo.jinja
    - template: jinja
    - mode: 755
    - user: {{ mongo_user }}
    - group: {{ mongo_group }}
    - defaults:
        cwd: /data/utils/migration
        mongo_exe: {{ mongo_exe }}

app_boot_fix_mongo:
  cmd.run:
    - name: ./fix_mongo.sh
    - runas: {{ mongo_user }}
    - cwd: /data/utils/migration
    - onlyif: |
        [ "{{ hostname }}.{{ domain }}:27017" == $({{ mongo_exe }} localhost:27017/maestro --ssl --quiet --eval "db.isMaster().primary") ] ||
        [ "{{ hostname }}:27017" == $({{ mongo_exe }} localhost:27017/maestro --ssl --quiet --eval "db.isMaster().primary") ]

{% if hbase_boot %}
app_boot_fix_hbase_sh:
  file.managed:
    - name: /data/utils/migration/fix_hbase.sh
    - source: salt://pod/app_boot/files/fix_hbase.jinja
    - template: jinja
    - mode: 755
    - user: {{ hbase_user }}
    - group: {{ hbase_group }}
    - defaults:
        cwd: /data/utils/migration
        hbase_exe: {{ hbase_exe }}

app_boot_fix_hbase:
  cmd.run:
    - name: ./fix_hbase.sh
    - runas: {{ hbase_user }}
    - cwd: /data/utils/migration
{% endif %}

