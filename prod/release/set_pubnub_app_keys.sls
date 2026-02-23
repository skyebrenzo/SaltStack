{% from 'common/env_vars.sls' import env, hostname, domain, stype,
                                     pod_name, pod_defaults, pod_config %}

{% if stype == 'mongo' or 'mongo' in stype %} #{

{% set mongo_script = 'update_pubnub_app_keys.js' %}
{% set utils_dir = '/data/utils' %}
{% set hotfixes_dir = '/data/utils/hotfixes' %}
{% set mongo_exe = '/opt/mongo/bin/mongo' %}
{% set run_hotfix = 'run_mongo_hotfix.sh' %}
{% set user = 'mongod' %}
{% set group = 'mongod' %}


{# android #}

{% set pubnub_a_mobileiron_pub_key = salt['pillar.get'](pod_defaults + ':pubnub_android_mobileiron_publish_key', '') %}
{% set pubnub_a_mobileiron_pub_key = salt['pillar.get'](pod_config + ':pubnub_android_mobileiron_publish_key', pubnub_a_mobileiron_pub_key) %}

{% set pubnub_a_mobileiron_sub_key = salt['pillar.get'](pod_defaults + ':pubnub_android_mobileiron_subscribe_key', '') %}
{% set pubnub_a_mobileiron_sub_key = salt['pillar.get'](pod_config + ':pubnub_android_mobileiron_subscribe_key', pubnub_a_mobileiron_sub_key) %}

{% set pubnub_a_intune_pub_key = salt['pillar.get'](pod_defaults + ':pubnub_android_intune_publish_key', '') %}
{% set pubnub_a_intune_pub_key = salt['pillar.get'](pod_config + ':pubnub_android_intune_publish_key', pubnub_a_intune_pub_key) %}

{% set pubnub_a_intune_sub_key = salt['pillar.get'](pod_defaults + ':pubnub_android_intune_subscribe_key', '') %}
{% set pubnub_a_intune_sub_key = salt['pillar.get'](pod_config + ':pubnub_android_intune_subscribe_key', pubnub_a_intune_sub_key) %}

{% set pubnub_a_good_pub_key = salt['pillar.get'](pod_defaults + ':pubnub_android_good_publish_key', '') %}
{% set pubnub_a_good_pub_key = salt['pillar.get'](pod_config + ':pubnub_android_good_publish_key', pubnub_a_good_pub_key) %}

{% set pubnub_a_good_sub_key = salt['pillar.get'](pod_defaults + ':pubnub_android_good_subscribe_key', '') %}
{% set pubnub_a_good_sub_key = salt['pillar.get'](pod_config + ':pubnub_android_good_subscribe_key', pubnub_a_good_sub_key) %}

{% set pubnub_a_play_pub_key = salt['pillar.get'](pod_defaults + ':pubnub_android_play_publish_key', '') %}
{% set pubnub_a_play_pub_key = salt['pillar.get'](pod_config + ':pubnub_android_play_publish_key', pubnub_a_play_pub_key) %}

{% set pubnub_a_play_sub_key = salt['pillar.get'](pod_defaults + ':pubnub_android_play_subscribe_key', '') %}
{% set pubnub_a_play_sub_key = salt['pillar.get'](pod_config + ':pubnub_android_play_subscribe_key', pubnub_a_play_sub_key) %}


{# ios #}

{% set pubnub_i_mobileiron_pub_key = salt['pillar.get'](pod_defaults + ':pubnub_ios_mobileiron_publish_key', '') %}
{% set pubnub_i_mobileiron_pub_key = salt['pillar.get'](pod_config + ':pubnub_ios_mobileiron_publish_key', pubnub_i_mobileiron_pub_key) %}

{% set pubnub_i_mobileiron_sub_key = salt['pillar.get'](pod_defaults + ':pubnub_ios_mobileiron_subscribe_key', '') %}
{% set pubnub_i_mobileiron_sub_key = salt['pillar.get'](pod_config + ':pubnub_ios_mobileiron_subscribe_key', pubnub_i_mobileiron_sub_key) %}

{% set pubnub_i_intune_pub_key = salt['pillar.get'](pod_defaults + ':pubnub_ios_intune_publish_key', '') %}
{% set pubnub_i_intune_pub_key = salt['pillar.get'](pod_config + ':pubnub_ios_intune_publish_key', pubnub_i_intune_pub_key) %}

{% set pubnub_i_intune_sub_key = salt['pillar.get'](pod_defaults + ':pubnub_ios_intune_subscribe_key', '') %}
{% set pubnub_i_intune_sub_key = salt['pillar.get'](pod_config + ':pubnub_ios_intune_subscribe_key', pubnub_i_intune_sub_key) %}

{% set pubnub_i_good_pub_key = salt['pillar.get'](pod_defaults + ':pubnub_ios_good_publish_key', '') %}
{% set pubnub_i_good_pub_key = salt['pillar.get'](pod_config + ':pubnub_ios_good_publish_key', pubnub_i_good_pub_key) %}

{% set pubnub_i_good_sub_key = salt['pillar.get'](pod_defaults + ':pubnub_ios_good_subscribe_key', '') %}
{% set pubnub_i_good_sub_key = salt['pillar.get'](pod_config + ':pubnub_ios_good_subscribe_key', pubnub_i_good_sub_key) %}

{% set pubnub_i_comm_pub_key = salt['pillar.get'](pod_defaults + ':pubnub_ios_communicate_publish_key', '') %}
{% set pubnub_i_comm_pub_key = salt['pillar.get'](pod_config + ':pubnub_ios_communicate_publish_key', pubnub_i_comm_pub_key) %}

{% set pubnub_i_comm_sub_key = salt['pillar.get'](pod_defaults + ':pubnub_ios_communicate_subscribe_key', '') %}
{% set pubnub_i_comm_sub_key = salt['pillar.get'](pod_config + ':pubnub_ios_communicate_subscribe_key', pubnub_i_comm_sub_key) %}


set_pubnub_app_keys_podname:
  cmd.run:
    - name: echo {{ pod_name }}

set_pubnub_app_keys_copy_run_mongo_hostfix_sh:
  file.managed:
    - name: {{ utils_dir }}/{{ run_hotfix }}
    - source: salt://release/files/{{ run_hotfix }}
    - mode: 755
    - user: {{ user }}
    - group: {{ group }}

set_pubnub_app_keys_copy_mongo_script:
  file.managed:
    - name: {{ hotfixes_dir }}/{{ mongo_script }}
    - source: salt://release/files/{{ mongo_script }}
    - mode: 755
    - user: {{ user }}
    - group: {{ group }}
    - show_diff: False
    - makedirs: True

{# android #}

set_pubnub_app_keys_replace_a_mobileiron_pub_key:
  file.replace:
    - name: {{ hotfixes_dir }}/{{ mongo_script }}
    - pattern: REPLACE_ME_PUBNUB_ANDROID_MOBILEIRON_PUBLISH_KEY
    - repl: {{ pubnub_a_mobileiron_pub_key }}
    - backup: False
    - show_changes: False

set_pubnub_app_keys_replace_a_mobileiron_sub_key:
  file.replace:
    - name: {{ hotfixes_dir }}/{{ mongo_script }}
    - pattern: REPLACE_ME_PUBNUB_ANDROID_MOBILEIRON_SUBSCRIBE_KEY
    - repl: {{ pubnub_a_mobileiron_sub_key }}
    - backup: False
    - show_changes: False

set_pubnub_app_keys_replace_a_intune_pub_key:
  file.replace:
    - name: {{ hotfixes_dir }}/{{ mongo_script }}
    - pattern: REPLACE_ME_PUBNUB_ANDROID_INTUNE_PUBLISH_KEY
    - repl: {{ pubnub_a_intune_pub_key }}
    - backup: False
    - show_changes: False

set_pubnub_app_keys_replace_a_intune_sub_key:
  file.replace:
    - name: {{ hotfixes_dir }}/{{ mongo_script }}
    - pattern: REPLACE_ME_PUBNUB_ANDROID_INTUNE_SUBSCRIBE_KEY
    - repl: {{ pubnub_a_intune_sub_key }}
    - backup: False
    - show_changes: False

set_pubnub_app_keys_replace_a_good_pub_key:
  file.replace:
    - name: {{ hotfixes_dir }}/{{ mongo_script }}
    - pattern: REPLACE_ME_PUBNUB_ANDROID_GOOD_PUBLISH_KEY
    - repl: {{ pubnub_a_good_pub_key }}
    - backup: False
    - show_changes: False

set_pubnub_app_keys_replace_a_good_sub_key:
  file.replace:
    - name: {{ hotfixes_dir }}/{{ mongo_script }}
    - pattern: REPLACE_ME_PUBNUB_ANDROID_GOOD_SUBSCRIBE_KEY
    - repl: {{ pubnub_a_good_sub_key }}
    - backup: False
    - show_changes: False

set_pubnub_app_keys_replace_a_play_pub_key:
  file.replace:
    - name: {{ hotfixes_dir }}/{{ mongo_script }}
    - pattern: REPLACE_ME_PUBNUB_ANDROID_PLAY_PUBLISH_KEY
    - repl: {{ pubnub_a_play_pub_key }}
    - backup: False
    - show_changes: False

set_pubnub_app_keys_replace_a_play_sub_key:
  file.replace:
    - name: {{ hotfixes_dir }}/{{ mongo_script }}
    - pattern: REPLACE_ME_PUBNUB_ANDROID_PLAY_SUBSCRIBE_KEY
    - repl: {{ pubnub_a_play_sub_key }}
    - backup: False
    - show_changes: False


{# ios #}

set_pubnub_app_keys_replace_i_mobileiron_pub_key:
  file.replace:
    - name: {{ hotfixes_dir }}/{{ mongo_script }}
    - pattern: REPLACE_ME_PUBNUB_IOS_MOBILEIRON_PUBLISH_KEY
    - repl: {{ pubnub_i_mobileiron_pub_key }}
    - backup: False
    - show_changes: False

set_pubnub_app_keys_replace_i_mobileiron_sub_key:
  file.replace:
    - name: {{ hotfixes_dir }}/{{ mongo_script }}
    - pattern: REPLACE_ME_PUBNUB_IOS_MOBILEIRON_SUBSCRIBE_KEY
    - repl: {{ pubnub_i_mobileiron_sub_key }}
    - backup: False
    - show_changes: False

set_pubnub_app_keys_replace_i_intune_pub_key:
  file.replace:
    - name: {{ hotfixes_dir }}/{{ mongo_script }}
    - pattern: REPLACE_ME_PUBNUB_IOS_INTUNE_PUBLISH_KEY
    - repl: {{ pubnub_i_intune_pub_key }}
    - backup: False
    - show_changes: False

set_pubnub_app_keys_replace_i_intune_sub_key:
  file.replace:
    - name: {{ hotfixes_dir }}/{{ mongo_script }}
    - pattern: REPLACE_ME_PUBNUB_IOS_INTUNE_SUBSCRIBE_KEY
    - repl: {{ pubnub_i_intune_sub_key }}
    - backup: False
    - show_changes: False

set_pubnub_app_keys_replace_i_good_pub_key:
  file.replace:
    - name: {{ hotfixes_dir }}/{{ mongo_script }}
    - pattern: REPLACE_ME_PUBNUB_IOS_GOOD_PUBLISH_KEY
    - repl: {{ pubnub_i_good_pub_key }}
    - backup: False
    - show_changes: False

set_pubnub_app_keys_replace_i_good_sub_key:
  file.replace:
    - name: {{ hotfixes_dir }}/{{ mongo_script }}
    - pattern: REPLACE_ME_PUBNUB_IOS_GOOD_SUBSCRIBE_KEY
    - repl: {{ pubnub_i_good_sub_key }}
    - backup: False
    - show_changes: False

set_pubnub_app_keys_replace_i_comm_pub_key:
  file.replace:
    - name: {{ hotfixes_dir }}/{{ mongo_script }}
    - pattern: REPLACE_ME_PUBNUB_IOS_COMMUNICATE_PUBLISH_KEY
    - repl: {{ pubnub_i_comm_pub_key }}
    - backup: False
    - show_changes: False

set_pubnub_app_keys_replace_i_comm_sub_key:
  file.replace:
    - name: {{ hotfixes_dir }}/{{ mongo_script }}
    - pattern: REPLACE_ME_PUBNUB_IOS_COMMUNICATE_SUBSCRIBE_KEY
    - repl: {{ pubnub_i_comm_sub_key }}
    - backup: False
    - show_changes: False


set_pubnub_app_keys_run_mongo_script:
  cmd.run:
    - name: sh {{ utils_dir }}/{{ run_hotfix }} {{ hotfixes_dir }}/{{ mongo_script }}
    - runas: {{ user }}
    - onlyif: |
        [ "{{ hostname }}.{{ domain }}:27017" == $({{ mongo_exe }} $(hostname):27017/maestro --ssl --sslAllowInvalidCertificates --quiet --eval "db.isMaster().primary") ] ||
        [ "{{ hostname }}:27017" == $({{ mongo_exe }} $(hostname):27017/maestro --ssl --sslAllowInvalidCertificates --quiet --eval "db.isMaster().primary") ]

{% endif %} #}
