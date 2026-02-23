
{% from 'common/env_vars.sls' import stype,pod_name,pod_defaults,hostname,domain,env %}
{% from 'mongodb_atlas/config.sls' import mongodb_atlas_active,mongodb_atlas_client_minion,mongodb_atlas_hosts,mongodb_atlas_username,mongodb_atlas_password,mongodb_atlas_replica_set %}

{% if stype == 'mongo' or 'mongo' in stype or stype == 'mongodb_atlas_client' or 'mongodb_atlas_client' in stype %}

{% set mongo_script = 'ESI-5802.js' %}
{% set utils_dir = '/data/utils' %}
{% set hotfixes_dir = '/data/utils/hotfixes' %}
{% set mongo_exe = '/opt/mongo/bin/mongo' %}
{% set run_hotfix = 'run_mongo_hotfix.sh' %}
{% set user = 'mongod' %}
{% set group = 'mongod' %}
patch_create_hotfixes_dir:
  file.directory:
    - name: {{ hotfixes_dir }}
    - mode: 755
    - user: {{ user }}
    - group: {{ group }}

patch_copy_run_mongo_hostfix_sh:
  file.managed:
    - name: {{ utils_dir }}/{{ run_hotfix }}
    - source: salt://mongodb_atlas/release/files/{{ run_hotfix }}
    - mode: 755
    - user: {{ user }}
    - group: {{ group }}

patch_mongo_script:
  file.managed:
    - name: {{ hotfixes_dir }}/{{ mongo_script }}
    - source: salt://patches/files/{{ mongo_script }}
    - user: {{ user }}
    - group: {{ group }}
    - mode: 755
    - showdiff: False

patch_run_mongo_script_atlas:
  cmd.run:
    - name: sh {{ utils_dir }}/{{ run_hotfix }} {{ hotfixes_dir }}/{{ mongo_script }}
    - runas: {{ user }}
    - env:
      - MONGODB_ATLAS_ACTIVE: {{ mongodb_atlas_active }}
      - MONGODB_ATLAS_USERNAME: {{ mongodb_atlas_username }}
      - MONGODB_ATLAS_PASSWORD: {{ mongodb_atlas_password }}
      - MONGODB_ATLAS_HOSTS: {{ mongodb_atlas_hosts }}
      - MONGODB_ATLAS_REPLICA_SET: {{ mongodb_atlas_replica_set }}
    - stateful: True
{% endif %}
