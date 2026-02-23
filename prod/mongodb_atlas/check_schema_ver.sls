{% from 'common/env_vars.sls' import pod_defaults,pod_config,stype,hostname,domain,user,group %}
{% from 'mongodb_atlas/config.sls' import mongodb_atlas_active,mongodb_atlas_hosts,mongodb_atlas_username,mongodb_atlas_password,mongodb_atlas_replica_set %}

{% if stype == 'mongodb_atlas_client' or 'mongodb_atlas_client' in stype %}

{% set utils_dir = '/data/utils' %}
{% set user = 'mongod' %}
{% set group = 'mongod' %}
{% set run_scripts = 'mongo_schema_check.sh' %}

mongo_utils_dir:
  file.directory:
    - name: {{ utils_dir }}
    - mode: 755

check_mongo_schema_version_file:
  file.managed:
    - name: {{ utils_dir }}/{{ run_scripts }}
    - source: salt://mongodb_atlas/files/{{ run_scripts }}
    - mode: 755
    - user: {{ user }}
    - group: {{ group }}

check_mongo_schema_version_run:
  cmd.run:
    - name: sh {{ utils_dir }}/{{ run_scripts }}
    - runas: {{ user }}
    - env:
      - MONGODB_ATLAS_ACTIVE: {{ mongodb_atlas_active }}
      - MONGODB_ATLAS_USERNAME: {{ mongodb_atlas_username }}
      - MONGODB_ATLAS_PASSWORD: {{ mongodb_atlas_password }}
      - MONGODB_ATLAS_HOSTS: {{ mongodb_atlas_hosts }}
      - MONGODB_ATLAS_REPLICA_SET: {{ mongodb_atlas_replica_set }}

{% endif %}