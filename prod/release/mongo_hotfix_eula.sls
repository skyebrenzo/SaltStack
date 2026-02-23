{% from 'common/env_vars.sls' import pod_defaults,stype,pod_config,hostname,domain %}

{% set eula = salt['pillar.get'](pod_defaults + ':eula') %}
{% set eula = salt['pillar.get'](pod_config + ':eula', eula) %}
{% set eula = salt['grains.get']('eula', eula) %}

{% set utils_dir = '/data/utils' %}
{% set hotfixes_dir = '/data/utils/hotfixes' %}
{% set mongo_exe = '/opt/mongo/bin/mongo' %}
{% set hotfix_file = 'hotfixes/mongo_hotfix_ESS-5992_EULA_' + eula|upper + '.js' %}
{% set run_hotfix = 'run_mongo_hotfix.sh' %}

{% set user = 'mongod' %}
{% set group = 'mongod' %}

{% if stype == 'mongo' or 'mongo' in stype %}

release_run_mongo_hotfixes_eula_echo1:
  cmd.run:
    - name: echo "hotfix_file {{ hotfix_file }}"

release_mongo_hotfixes_eula_dir:
  file.directory:
    - name: {{ hotfixes_dir }}
    - mode: 755
    - user: centos
    - group: centos

release_run_mongo_hotfixes_eula_copy_file:
  file.managed:
    - name: {{ utils_dir }}/{{ hotfix_file }}
    - source: salt://release/files/{{ hotfix_file }}
    - mode: 755
    - user: {{ user }}
    - group: {{ group }}

release_run_mongo_hotfixes_eula_sh:
  file.managed:
    - name: {{ utils_dir }}/{{ run_hotfix }}
    - source: salt://release/files/{{ run_hotfix }}
    - mode: 755
    - user: {{ user }}
    - group: {{ group }}

release_run_mongo_hotfix_eula_scripts_sh_run:
  cmd.run:
    - name: sh {{ utils_dir }}/{{ run_hotfix }} {{ utils_dir }}/{{ hotfix_file }}
    - runas: {{ user }}

{% else %}

release_run_mongo_hotfixes_mongo_not_in_stype:
  cmd.run:
    - name: echo "Mongo is not present in stype. Skipping instance."

{% endif %}

