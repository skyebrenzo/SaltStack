{% from 'common/env_vars.sls' import pod_defaults,pod_config,stype,hostname,domain,user,group %}
{% from 'mongodb_atlas/config.sls' import mongodb_atlas_active,mongodb_atlas_hosts,mongodb_atlas_username,mongodb_atlas_password,mongodb_atlas_replica_set %}

mongodb_atlas_release_mongo_scripts_nop:
  test.nop

{% if stype == 'mongodb_atlas_client' or 'mongodb_atlas_client' in stype %}

release_mongo_scripts_sh_starting:
  cmd.run:
    - name: echo "Starting..."

{% set utils_dir = '/data/utils' %}
{% set migration_dir = '/data/utils/migration' %}
{% set sbe_dir = '/data/utils/sbe' %}
{% set mongo_exe = '/opt/mongo/bin/mongo' %}
{% set user = 'mongod' %}
{% set group = 'mongod' %}
{% set run_scripts = 'run_mongo_scripts.sh' %}
{% set current = 'current_mongo.txt' %}

#----------------------------------------------------------------------------
# get pubnub replace_me keys from salt pilllars
#----------------------------------------------------------------------------
{% set pubnub_android_play_publish_key    = salt['pillar.get'](pod_defaults + ':pubnub_android_play_publish_key') %}
{% set pubnub_android_play_publish_key    = salt['pillar.get'](pod_config   + ':pubnub_android_play_publish_key', pubnub_android_play_publish_key) %}

{% set pubnub_android_play_subscribe_key  = salt['pillar.get'](pod_defaults + ':pubnub_android_play_subscribe_key') %}
{% set pubnub_android_play_subscribe_key  = salt['pillar.get'](pod_config   + ':pubnub_android_play_subscribe_key', pubnub_android_play_subscribe_key) %}

{% set pubnub_android_good_publish_key    = salt['pillar.get'](pod_defaults + ':pubnub_android_good_publish_key') %}
{% set pubnub_android_good_publish_key    = salt['pillar.get'](pod_config   + ':pubnub_android_good_publish_key', pubnub_android_good_publish_key) %}

{% set pubnub_android_good_subscribe_key  = salt['pillar.get'](pod_defaults + ':pubnub_android_good_subscribe_key') %}
{% set pubnub_android_good_subscribe_key  = salt['pillar.get'](pod_config   + ':pubnub_android_good_subscribe_key', pubnub_android_good_subscribe_key) %}

{% set pubnub_ios_communicate_publish_key  = salt['pillar.get'](pod_defaults + ':pubnub_ios_communicate_publish_key') %}
{% set pubnub_ios_communicate_publish_key  = salt['pillar.get'](pod_config   + ':pubnub_ios_communicate_publish_key', pubnub_ios_communicate_publish_key) %}

{% set pubnub_ios_communicate_subscribe_key  = salt['pillar.get'](pod_defaults + ':pubnub_ios_communicate_subscribe_key') %}
{% set pubnub_ios_communicate_subscribe_key  = salt['pillar.get'](pod_config   + ':pubnub_ios_communicate_subscribe_key', pubnub_ios_communicate_subscribe_key) %}

{% set pubnub_ios_good_publish_key  = salt['pillar.get'](pod_defaults + ':pubnub_ios_good_publish_key') %}
{% set pubnub_ios_good_publish_key  = salt['pillar.get'](pod_config   + ':pubnub_ios_good_publish_key', pubnub_ios_good_publish_key) %}

{% set pubnub_ios_good_subscribe_key  = salt['pillar.get'](pod_defaults + ':pubnub_ios_good_subscribe_key') %}
{% set pubnub_ios_good_subscribe_key  = salt['pillar.get'](pod_config   + ':pubnub_ios_good_subscribe_key', pubnub_ios_good_subscribe_key) %}

{% set pubnub_ios_mobileiron_publish_key  = salt['pillar.get'](pod_defaults + ':pubnub_ios_mobileiron_publish_key') %}
{% set pubnub_ios_mobileiron_publish_key  = salt['pillar.get'](pod_config   + ':pubnub_ios_mobileiron_publish_key', pubnub_ios_mobileiron_publish_key) %}

{% set pubnub_ios_mobileiron_subscribe_key  = salt['pillar.get'](pod_defaults + ':pubnub_ios_mobileiron_subscribe_key') %}
{% set pubnub_ios_mobileiron_subscribe_key  = salt['pillar.get'](pod_config   + ':pubnub_ios_mobileiron_subscribe_key', pubnub_ios_mobileiron_subscribe_key) %}


release_mongo_utils:
  file.directory:
    - name: {{ utils_dir }}
    - mode: 755

release_mongo_migration:
  file.directory:
    - name: {{ migration_dir }}
    - mode: 755
    - user: {{ user }}
    - group: {{ group }}

release_mongo_sbe:
  file.directory:
    - name: {{ sbe_dir }}
    - mode: 755

release_current_mongo_txt:
  file.managed:
    - name: {{ sbe_dir }}/{{ current }}
    - mode: 755
    - user: {{ user }}
    - group: {{ group }}
    - replace: False

release_run_mongo_scripts_sh:
  file.managed:
    - name: {{ utils_dir }}/{{ run_scripts }}
    - source: salt://mongodb_atlas/release/files/{{ run_scripts }}
    - mode: 755
    - user: {{ user }}
    - group: {{ group }}

#--------------------------------------------------------------------------
# loop thru migration files for replace_me patterns
# limit to pubnub files to avoid VALUE_TRIMMED issue
# https://github.com/saltstack/salt/issues/37700
#--------------------------------------------------------------------------
{% for file in salt['file.find'](migration_dir, type='f', name='*pubnub*') %}

release_mongo_scripts_{{ file }}_replace_me_pubnub_android_play_publish_key:
  file.replace:
    - name: {{ file }}
    - pattern: <REPLACE_ME_PUBNUB_ANDROID_PLAY_PUBLISH_KEY>
    - repl: '{{ pubnub_android_play_publish_key }}'
    - backup: False
    - show_changes: False

release_mongo_scripts_{{ file }}_replace_me_pubnub_android_play_subscribe_key:
  file.replace:
    - name: {{ file }}
    - pattern: <REPLACE_ME_PUBNUB_ANDROID_PLAY_SUBSCRIBE_KEY>
    - repl: '{{ pubnub_android_play_subscribe_key }}'
    - backup: False
    - show_changes: False

release_mongo_scripts_{{ file }}_replace_me_pubnub_android_good_publish_key:
  file.replace:
    - name: {{ file }}
    - pattern: <REPLACE_ME_PUBNUB_ANDROID_GOOD_PUBLISH_KEY>
    - repl: '{{ pubnub_android_good_publish_key }}'
    - backup: False
    - show_changes: False

release_mongo_scripts_{{ file }}_replace_me_pubnub_android_good_subscribe_key:
  file.replace:
    - name: {{ file }}
    - pattern: <REPLACE_ME_PUBNUB_ANDROID_GOOD_SUBSCRIBE_KEY>
    - repl: '{{ pubnub_android_good_subscribe_key }}'
    - backup: False
    - show_changes: False

release_mongo_scripts_{{ file }}_replace_me_pubnub_ios_communicate_publish_key:
  file.replace:
    - name: {{ file }}
    - pattern: <REPLACE_ME_PUBNUB_IOS_COMMUNICATE_PUBLISH_KEY>
    - repl: '{{ pubnub_ios_communicate_publish_key }}'
    - backup: False
    - show_changes: False

release_mongo_scripts_{{ file }}_replace_me_pubnub_ios_communicate_subscribe_key:
  file.replace:
    - name: {{ file }}
    - pattern: <REPLACE_ME_PUBNUB_IOS_COMMUNICATE_SUBSCRIBE_KEY>
    - repl: '{{ pubnub_ios_communicate_subscribe_key }}'
    - backup: False
    - show_changes: False

release_mongo_scripts_{{ file }}_replace_me_pubnub_ios_good_publish_key:
  file.replace:
    - name: {{ file }}
    - pattern: <REPLACE_ME_PUBNUB_IOS_GOOD_PUBLISH_KEY>
    - repl: '{{ pubnub_ios_good_publish_key }}'
    - backup: False
    - show_changes: False

release_mongo_scripts_{{ file }}_replace_me_pubnub_ios_good_subscribe_key:
  file.replace:
    - name: {{ file }}
    - pattern: <REPLACE_ME_PUBNUB_IOS_GOOD_SUBSCRIBE_KEY>
    - repl: '{{ pubnub_ios_good_subscribe_key }}'
    - backup: False
    - show_changes: False

release_mongo_scripts_{{ file }}_replace_me_pubnub_ios_mobileiron_publish_key:
  file.replace:
    - name: {{ file }}
    - pattern: <REPLACE_ME_PUBNUB_IOS_MOBILEIRON_PUBLISH_KEY>
    - repl: '{{ pubnub_ios_mobileiron_publish_key }}'
    - backup: False
    - show_changes: False

release_mongo_scripts_{{ file }}_replace_me_pubnub_ios_mobileiron_subscribe_key:
  file.replace:
    - name: {{ file }}
    - pattern: <REPLACE_ME_PUBNUB_IOS_MOBILEIRON_SUBSCRIBE_KEY>
    - repl: '{{ pubnub_ios_mobileiron_subscribe_key }}'
    - backup: False
    - show_changes: False

{% endfor %} # loop thru migration files for replace_me patterns

release_run_mongo_scripts_sh_run:
  cmd.run:
    - name: sh {{ utils_dir }}/{{ run_scripts }}
    - runas: {{ user }}
    - env:
      - MONGODB_ATLAS_ACTIVE: {{ mongodb_atlas_active }}
      - MONGODB_ATLAS_USERNAME: {{ mongodb_atlas_username }}
      - MONGODB_ATLAS_PASSWORD: {{ mongodb_atlas_password }}
      - MONGODB_ATLAS_HOSTS: {{ mongodb_atlas_hosts }}
      - MONGODB_ATLAS_REPLICA_SET: {{ mongodb_atlas_replica_set }}

release_run_mongo_scripts_sh_stopping:
  cmd.run:
    - name: echo stopping...

{% endif %}
