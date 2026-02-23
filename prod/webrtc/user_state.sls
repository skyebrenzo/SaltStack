{% from 'common/env_vars.sls' import stype,pod_name,pod_defaults,hostname,domain,env %}

{% set mongo_user_state_script = 'check_active_users.js' %}
{% set mongo_user_state_jinja = 'check_active_state.jinja' %}
{% set utils_dir = '/data/utils' %}
{% set hotfixes_dir = '/data/utils/hotfixes' %}
{% set mongo_exe = '/opt/mongo/bin/mongo' %}
{% set run_hotfix = 'run_mongo_hotfix.sh' %}
{% set user = 'mongod' %}
{% set group = 'mongod' %}

{% if stype == 'mongo' or 'mongo' in stype %}

config_webrtc_create_hotfixes_dir:
  file.directory:
    - name: {{ hotfixes_dir }}
    - mode: 755
    - user: {{ user }}
    - group: {{ group }}

config_webrtc_copy_run_mongo_hostfix_sh:
  file.managed:
    - name: {{ utils_dir }}/{{ run_hotfix }}
    - source: salt://release/files/{{ run_hotfix }}
    - mode: 755
    - user: {{ user }}
    - group: {{ group }}

config_webrtc_active_mongo_script:
  file.managed:
    - name: {{ hotfixes_dir }}/{{ mongo_user_state_script }}
    - source: salt://webrtc/files/{{ mongo_user_state_jinja }}
    - user: {{ user }}
    - group: {{ group }}
    - mode: 755
    - template: jinja
    - defaults:
        pod_vanity_name: {{ pod_name }}
    - showdiff: False

config_webrtc_run_mongo_user_state_script:
  cmd.run:
    - name: sh {{ utils_dir }}/{{ run_hotfix }} {{ hotfixes_dir }}/{{ mongo_user_state_script }}
    - runas: {{ user }}
    - onlyif: |
        [ "{{ hostname }}.{{ domain }}:27017" == $({{ mongo_exe }} localhost:27017/maestro --ssl --sslAllowInvalidCertificates --quiet --eval "db.isMaster().primary") ] ||
        [ "{{ hostname }}:27017" == $({{ mongo_exe }} localhost:27017/maestro --ssl --sslAllowInvalidCertificates --quiet --eval "db.isMaster().primary") ]

{% endif %}
