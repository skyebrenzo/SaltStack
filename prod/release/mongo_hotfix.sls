{% from 'common/env_vars.sls' import hostname,stype,domain,user,group %}
{% from 'mongodb_atlas/config.sls' import mongodb_atlas_active,mongodb_atlas_client_minion,mongodb_atlas_hosts,mongodb_atlas_username,mongodb_atlas_password,mongodb_atlas_replica_set %}

{# To Run:  #}
{# salt '*aha1' state.sls release.mongo_hotfix pillar="{'hotfix_file': 'hotfixes/<HOTFIX_FILE>'}" saltenv=prod #}

{% set utils_dir = '/data/utils' %}
{% set hotfixes_dir = '/data/utils/hotfixes' %}
{% set mongo_exe = '/opt/mongo/bin/mongo' %}
{% set hotfix_file = salt['pillar.get']('hotfix_file') %}
{% set run_hotfix = 'run_mongo_hotfix.sh' %}

{% set user = 'mongod' %}
{% set group = 'mongod' %}

{% if stype == 'mongo' or 'mongo' in stype or stype == 'mongodb_atlas_client' or 'mongodb_atlas_client' in stype %}

release_run_mongo_hotfixes_starting:
  cmd.run:
    - name: echo "Starting..."

release_mongo_hotfixes_dir:
  file.directory:
    - name: {{ hotfixes_dir }}
    - mode: 755
    - user: {{ user }}
    - group: {{ group }}

release_run_mongo_hotfixes_copy_file:
  file.managed:
    - name: {{ utils_dir }}/{{ hotfix_file }}
    - source: salt://release/files/{{ hotfix_file }}
    - mode: 755
    - user: {{ user }}
    - group: {{ group }}

release_run_mongo_hotfix_sh:
  file.managed:
    - name: {{ utils_dir }}/{{ run_hotfix }}
  {% if mongodb_atlas_active == True and hostname == mongodb_atlas_client_minion %}
    - source: salt://mongodb_atlas/release/files/{{ run_hotfix }}
  {% else %}
    - source: salt://release/files/{{ run_hotfix }}
  {% endif %}
    - mode: 755
    - user: {{ user }}
    - group: {{ group }}

{% if mongodb_atlas_active == True and hostname == mongodb_atlas_client_minion %}
release_run_mongo_scripts_sh_run_atlas:
  cmd.run:
    - name: sh {{ utils_dir }}/{{ run_hotfix }} {{ utils_dir }}/{{ hotfix_file }}
    - runas: {{ user }}
    - env:
      - MONGODB_ATLAS_ACTIVE: {{ mongodb_atlas_active }}
      - MONGODB_ATLAS_USERNAME: {{ mongodb_atlas_username }}
      - MONGODB_ATLAS_PASSWORD: {{ mongodb_atlas_password }}
      - MONGODB_ATLAS_HOSTS: {{ mongodb_atlas_hosts }}
      - MONGODB_ATLAS_REPLICA_SET: {{ mongodb_atlas_replica_set }}
{% else %}
release_run_mongo_scripts_sh_run:
  cmd.run:
    - name: sh {{ utils_dir }}/{{ run_hotfix }} {{ utils_dir }}/{{ hotfix_file }}
    - runas: {{ user }}
    - onlyif: |
        [ "{{ hostname }}.{{ domain }}:27017" == $({{ mongo_exe }} $(hostname):27017/maestro --ssl --sslAllowInvalidCertificates --quiet --eval "db.isMaster().primary") ] ||
        [ "{{ hostname }}:27017" == $({{ mongo_exe }} $(hostname):27017/maestro --ssl --sslAllowInvalidCertificates --quiet --eval "db.isMaster().primary") ]
{% endif %}

release_run_mongo_hotfixes_stopping:
  cmd.run:
    - name: echo stopping...

{% else %}

release_run_mongo_hotfixes_mongo_not_in_stype:
  cmd.run:
    - name: echo "Mongo is not present in stype. Skipping instance."

{% endif %}
