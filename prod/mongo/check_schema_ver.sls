{% from 'common/env_vars.sls' import pod_defaults,pod_config,stype,hostname,domain,user,group %}
{% if stype == 'mongo' or 'mongo' in stype %}

{% set utils_dir = '/data/utils' %}
{% set run_scripts = 'mongo_schema_check.sh' %}
{% set mongo_exe = '/opt/mongo/bin/mongo' %}
{% set user = 'mongod' %}
{% set group = 'mongod' %}

mongo_utils_dir:
  file.directory:
    - name: {{ utils_dir }}
    - mode: 755

check_mongo_schema_version_file:
  file.managed:
    - name: {{ utils_dir }}/{{ run_scripts }}
    - source: salt://mongo/files/{{ run_scripts }}
    - mode: 755
    - user: {{ user }}
    - group: {{ group }}

check_mongo_schema_version_run:
  cmd.run:
    - name: sh {{ utils_dir }}/{{ run_scripts }}
    - runas: {{ user }}
    - onlyif: |
        [ "{{ hostname }}.{{ domain }}:27017" == $({{ mongo_exe }} $(hostname):27017/maestro --ssl --sslAllowInvalidCertificates --quiet --eval "db.isMaster().primary") ] ||
        [ "{{ hostname }}:27017" == $({{ mongo_exe }} $(hostname):27017/maestro --ssl --sslAllowInvalidCertificates --quiet --eval "db.isMaster().primary") ]

{% endif %}
