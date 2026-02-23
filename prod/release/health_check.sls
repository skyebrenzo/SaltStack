{% from 'common/env_vars.sls' import hostname,domain %}

{% set utils_dir = '/data/utils' %}
{% set migration_dir = '/data/utils/migration' %}
{% set sbe_dir = '/data/utils/sbe' %}
{% set mongo_exe = '/opt/mongo/bin/mongo' %}
{% set user = 'mongod' %}
{% set group = 'mongod' %}
{% set run_scripts = 'run_mongo_scripts.sh' %}
{% set current = 'current_mongo.txt' %}

release_healthcheck_run_mongo_scripts_sh_starting:
  cmd.run:
    - name: echo "Starting..."

release_healthcheck_mongo_utils:
  file.directory:
    - name: {{ utils_dir }}
    - mode: 755
    - user: centos
    - group: centos

release_healthcheck_mongo_migration:
  file.directory:
    - name: {{ migration_dir }}
    - mode: 755
    - user: centos
    - group: centos

release_healthcheck_mongo_sbe:
  file.directory:
    - name: {{ sbe_dir }}
    - mode: 755
    - user: centos
    - group: centos

release_healthcheck_current_mongo_txt:
  file.managed:
    - name: {{ sbe_dir }}/{{ current }}
    - mode: 755
    - user: {{ user }}
    - group: {{ group }}
    - replace: False

release_healthcheck_run_mongo_scripts_sh:
  file.managed:
    - name: {{ utils_dir }}/{{ run_scripts }}
    - source: salt://release/files/{{ run_scripts }}
    - mode: 755
    - user: {{ user }}
    - group: {{ group }}

release_healthcheck_run_mongo_scripts_sh_run:
  cmd.run:
    - name: sh {{ utils_dir }}/{{ run_scripts }}
    - runas: {{ user }}
    - onlyif: |
        [ "{{ hostname }}.{{ domain }}:27017" == $({{ mongo_exe }} $(hostname):27017/maestro --ssl --quiet --eval "db.isMaster().primary") ] ||
        [ "{{ hostname }}:27017" == $({{ mongo_exe }} $(hostname):27017/maestro --ssl --quiet --eval "db.isMaster().primary") ]

release_healthcheck_run_mongo_scripts_sh_stopping:
  cmd.run:
    - name: echo stopping...

