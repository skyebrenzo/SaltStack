{% from 'common/env_vars.sls' import env, hostname, domain, stype,
                                     pod_name, pod_defaults, pod_config %}

{% if stype == 'mongo' or 'mongo' in stype %} #{

{% set mongo_script = 'update_pubnub_keys.js' %}
{% set utils_dir = '/data/utils' %}
{% set hotfixes_dir = '/data/utils/hotfixes' %}
{% set mongo_exe = '/opt/mongo/bin/mongo' %}
{% set run_hotfix = 'run_mongo_hotfix.sh' %}
{% set user = 'mongod' %}
{% set group = 'mongod' %}

{% set pubnub_publish_key = salt['pillar.get'](pod_defaults + ':pubnub_publish_key', '') %}
{% set pubnub_publish_key = salt['pillar.get'](pod_config + ':pubnub_publish_key', pubnub_publish_key) %}

{% set pubnub_subscribe_key = salt['pillar.get'](pod_defaults + ':pubnub_subscribe_key', '') %}
{% set pubnub_subscribe_key = salt['pillar.get'](pod_config + ':pubnub_subscribe_key', pubnub_subscribe_key) %}


set_pubnub_keys_podname:
  cmd.run:
    - name: echo {{ pod_name }}

set_pubnub_keys_copy_run_mongo_hostfix_sh:
  file.managed:
    - name: {{ utils_dir }}/{{ run_hotfix }}
    - source: salt://release/files/{{ run_hotfix }}
    - mode: 755
    - user: {{ user }}
    - group: {{ group }}

set_pubnub_keys_copy_mongo_script:
  file.managed:
    - name: {{ hotfixes_dir }}/{{ mongo_script }}
    - source: salt://release/files/{{ mongo_script }}
    - mode: 755
    - user: {{ user }}
    - group: {{ group }}
    - show_diff: False
    - makedirs: True

set_pubnub_keys_replace_pubnub_publish_key:
  file.replace:
    - name: {{ hotfixes_dir }}/{{ mongo_script }}
    - pattern: REPLACE_ME_PUBNUB_PUBLISH_KEY
    - repl: {{ pubnub_publish_key }}
    - backup: False
    - show_changes: False

set_pubnub_keys_replace_pubnub_subscribe_key:
  file.replace:
    - name: {{ hotfixes_dir }}/{{ mongo_script }}
    - pattern: REPLACE_ME_PUBNUB_SUBSCRIBE_KEY
    - repl: {{ pubnub_subscribe_key }}
    - backup: False
    - show_changes: False

set_pubnub_keys_run_mongo_script:
  cmd.run:
    - name: sh {{ utils_dir }}/{{ run_hotfix }} {{ hotfixes_dir }}/{{ mongo_script }}
    - runas: {{ user }}
    - onlyif: |
        [ "{{ hostname }}.{{ domain }}:27017" == $({{ mongo_exe }} $(hostname):27017/maestro --ssl --sslAllowInvalidCertificates --quiet --eval "db.isMaster().primary") ] ||
        [ "{{ hostname }}:27017" == $({{ mongo_exe }} $(hostname):27017/maestro --ssl --sslAllowInvalidCertificates --quiet --eval "db.isMaster().primary") ]

{% endif %} #}
