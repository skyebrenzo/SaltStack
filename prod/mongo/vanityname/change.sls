{% from 'common/env_vars.sls' import hostname,stype,domain,user,group,pod_config %}

{% set utils_dir = '/data/utils' %}
{% set hotfixes_dir = '/data/utils/hotfixes' %}
{% set mongo_exe = '/opt/mongo/bin/mongo' %}
{% set hotfix_file = 'ESDS-410-vanity-name-change.js' %}
{% set run_hotfix = 'vanityname_change_script.sh' %}
{% set install_keymanager = salt['pillar.get'](pod_config + ':install_keymanager', True) %}
{% set new_domain = salt['pillar.get']('new_domain') %}

{% set user = 'mongod' %}
{% set group = 'mongod' %}

{% if stype == 'mongo' or 'mongo' in stype %}

release_run_vanity_name_change_starting:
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
    - source: salt://mongo/vanityname/{{ hotfix_file }}
    - mode: 755
    - user: {{ user }}
    - group: {{ group }}

release_run_mongo_hotfix_sh:
  file.managed:
    - name: {{ utils_dir }}/{{ run_hotfix }}
    - source: salt://mongo/vanityname/{{ run_hotfix }}
    - mode: 755
    - user: {{ user }}
    - group: {{ group }}

release_run_mongo_scripts_sh_run:
  cmd.run:
    - name: sh {{ utils_dir }}/{{ run_hotfix }} {{ utils_dir }}/{{ hotfix_file }} {{ new_domain }} {{ install_keymanager }}
    - runas: {{ user }}
    - onlyif: |
        [ "{{ hostname }}.{{ domain }}:27017" == $({{ mongo_exe }} $(hostname):27017/maestro --ssl --sslAllowInvalidCertificates --quiet --eval "db.isMaster().primary") ] ||
        [ "{{ hostname }}:27017" == $({{ mongo_exe }} $(hostname):27017/maestro --ssl --sslAllowInvalidCertificates --quiet --eval "db.isMaster().primary") ]

release_run_mongo_hotfixes_stopping:
  cmd.run:
    - name: echo stopping...

{% else %}

release_run_vanity_name_change_mongo_not_in_stype:
  cmd.run:
    - name: echo "Mongo is not present in stype. Skipping instance."

{% endif %}
