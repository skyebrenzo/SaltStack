{# Configure WebRTC in Mongo #}

{% from 'common/env_vars.sls' import stype,pod_name,pod_defaults,hostname,domain,env %}
{% from 'mongodb_atlas/config.sls' import mongodb_atlas_active,mongodb_atlas_client_minion,mongodb_atlas_hosts,mongodb_atlas_username,mongodb_atlas_password,mongodb_atlas_replica_set %}
{% from 'webrtc/inc.sls' import
  webrtc_hosts_domain,
  webrtc_conf_url,
  webrtc_signaling_appid,
  webrtc_keystore_name,
  webrtc_keystore_password,
  webrtc_organizer_less,
  webrtc_audit_trail,
  webrtc_content_export,
  webrtc_large_meetings,
  webrtc_max_participants,
  webrtc_max_participants_large
%}

{% if stype == 'mongo' or 'mongo' in stype or stype == 'mongodb_atlas_client' or 'mongodb_atlas_client' in stype %}

{% set mongo_script = 'config_webrtc.js' %}
{% set mongo_script_jinja = 'config_webrtc.jinja' %}
{% set utils_dir = '/data/utils' %}
{% set hotfixes_dir = '/data/utils/hotfixes' %}
{% set mongo_exe = '/opt/mongo/bin/mongo' %}
{% set run_hotfix = 'run_mongo_hotfix.sh' %}
{% set user = 'mongod' %}
{% set group = 'mongod' %}
config_webrtc_create_hotfixes_dir:
  file.directory:
    - name: {{ hotfixes_dir }}
    - mode: 755
    - user: {{ user }}
    - group: {{ group }}

config_webrtc_copy_run_mongo_hostfix_sh:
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

config_webrtc_mongo_script:
  file.managed:
    - name: {{ hotfixes_dir }}/{{ mongo_script }}
    - source: salt://webrtc/files/{{ mongo_script_jinja }}
    - user: {{ user }}
    - group: {{ group }}
    - mode: 755
    - template: jinja
    - defaults:
        hostsDomain: {{ webrtc_hosts_domain }}
        v2ConferenceServiceUrl: {{ webrtc_conf_url }}
        signalingAppId: {{ webrtc_signaling_appid }}
        keyStoreName: {{ webrtc_keystore_name }}
        keyStorePassword: {{ webrtc_keystore_password }}
        auditTrail: {{ webrtc_audit_trail }}
        contentExport: {{ webrtc_content_export }}
        largeMeetings: {{ webrtc_large_meetings }}
        organizerLess: {{ webrtc_organizer_less }}
        maxParticipants: {{ webrtc_max_participants }}
        maxParticipantsForLargeMeetings: {{ webrtc_max_participants_large }}
    - showdiff: False

{% if mongodb_atlas_active == True and hostname == mongodb_atlas_client_minion %}
config_webrtc_run_mongo_script_atlas:
  cmd.run:
    - name: sh {{ utils_dir }}/{{ run_hotfix }} {{ hotfixes_dir }}/{{ mongo_script }}
    - runas: {{ user }}
    - env:
      - MONGODB_ATLAS_ACTIVE: {{ mongodb_atlas_active }}
      - MONGODB_ATLAS_USERNAME: {{ mongodb_atlas_username }}
      - MONGODB_ATLAS_PASSWORD: {{ mongodb_atlas_password }}
      - MONGODB_ATLAS_HOSTS: {{ mongodb_atlas_hosts }}
      - MONGODB_ATLAS_REPLICA_SET: {{ mongodb_atlas_replica_set }}
{% else %}
config_webrtc_run_mongo_script:
  cmd.run:
    - name: sh {{ utils_dir }}/{{ run_hotfix }} {{ hotfixes_dir }}/{{ mongo_script }}
    - runas: {{ user }}
    - onlyif: |
        [ "{{ hostname }}.{{ domain }}:27017" == $({{ mongo_exe }} localhost:27017/maestro --ssl --sslAllowInvalidCertificates --quiet --eval "db.isMaster().primary") ] ||
        [ "{{ hostname }}:27017" == $({{ mongo_exe }} localhost:27017/maestro --ssl --sslAllowInvalidCertificates --quiet --eval "db.isMaster().primary") ]
{% endif %}
{% endif %}
