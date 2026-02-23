{% from 'common/env_vars.sls' import stype,pod_name,pod_defaults,hostname,domain,env %}
{% from 'webrtc/inc.sls' import webrtc_keystore_password %}

{% set mongo_script = 'config_webrtc.js' %}
{% set mongo_script_jinja = 'config_webrtc.jinja' %}
{% set utils_dir = '/data/utils' %}
{% set hotfixes_dir = '/data/utils/hotfixes' %}
{% set mongo_exe = '/opt/mongo/bin/mongo' %}
{% set run_hotfix = 'run_mongo_hotfix.sh' %}
{% set user = 'mongod' %}
{% set group = 'mongod' %}

{% set rtc_cloud_cs = salt['pillar.get'](pod_name + ':rtc_cloud_cs', False)  %}
{% set rtc_cloud_cs = salt['pillar.get']('rtc_cloud_cs', rtc_cloud_cs) %}

{% if stype == 'mongo' or 'mongo' in stype %}
#vars
{% set rtc_cert_url = 'sbe.privateKey' %}
{% set rtc_acc_name = 'sbe.serviceAccount' %}
{% set mongo_serv_acc_script = 'config_webrtc_serv_acc.jinja' %}
{% set mongo_serv_acc = 'config_webrtc_serv_acc.js' %}
{% set cert_path = '/data/certs' %}
{% set rtc_serv_user = 'rtcservice' %}
{% set rtc_service_key = 'rtcservice_privatekey_cropped' %}
{% set rtc_service_pub = 'rtcservice_publickey' %}
{% set consul_token = salt['pillar.get']('consul_token', '') %}
{% set consul_token = salt['pillar.get'](pod_defaults + ':consul_sync_token', consul_token) %}
{% set consul_server = 'https://sym-infra-' + env + '-consul.symphony.com:8080' %}
{% set base_path = consul_server + '/v1/kv/' + env + '/infra/' + pod_name  %}


{% if rtc_cloud_cs == True %}

config_webrtc_create_rtcservice_user:
  cmd.run:
    - name: ./wenger.sh integration-provisioning-user -action CREATE_USER_WITH_CERT -username {{rtc_serv_user}} -accountType USER_PROVISIONING -displayName "Conference%20Service" -certPassword {{ webrtc_keystore_password }} -destCertPath {{cert_path}}
    - cwd: /data/utils/sbin
    - onlyif: |
        [ "{{ hostname }}.{{ domain }}:27017" == $({{ mongo_exe }} localhost:27017/maestro --ssl --sslAllowInvalidCertificates --quiet --eval "db.isMaster().primary") ] ||
        [ "{{ hostname }}:27017" == $({{ mongo_exe }} localhost:27017/maestro --ssl --sslAllowInvalidCertificates --quiet --eval "db.isMaster().primary") ]
    - unless: ls {{cert_path}}/{{rtc_service_key}}.pkcs8


config_webrtc_create_serv_key:
  cmd.script:
    - name: gen_rtc_key.sh
    - source: salt://webrtc/files/gen_rtc_key.sh
    - cwd: {{ cert_path }}
    - onlyif: |
        [ "{{ hostname }}.{{ domain }}:27017" == $({{ mongo_exe }} localhost:27017/maestro --ssl --sslAllowInvalidCertificates --quiet --eval "db.isMaster().primary") ] ||
        [ "{{ hostname }}:27017" == $({{ mongo_exe }} localhost:27017/maestro --ssl --sslAllowInvalidCertificates --quiet --eval "db.isMaster().primary") ]
    - unless: ls {{cert_path}}/{{rtc_service_key}}.pkcs8


config_webrtc_mongo_srv_script:
  file.managed:
    - name: {{ hotfixes_dir }}/{{ mongo_serv_acc }}
    - source: salt://webrtc/files/{{ mongo_serv_acc_script }}
    - user: {{ user }}
    - group: {{ group }}
    - mode: 755
    - template: jinja
    - defaults:
        rtc_service_user: {{ rtc_serv_user }}


config_webrtc_upload_cs_key:
  cmd.run:
    - name: curl --fail -k -X PUT -T {{cert_path}}/{{rtc_service_key}}.pkcs8 {{ base_path }}/rtc/cs/{{ rtc_cert_url }}?token={{consul_token }}
    - onlyif: |
        [ "{{ hostname }}.{{ domain }}:27017" == $({{ mongo_exe }} localhost:27017/maestro --ssl --sslAllowInvalidCertificates --quiet --eval "db.isMaster().primary") ] ||
        [ "{{ hostname }}:27017" == $({{ mongo_exe }} localhost:27017/maestro --ssl --sslAllowInvalidCertificates --quiet --eval "db.isMaster().primary") ]
    - require:
      - config_webrtc_create_serv_key
      - config_webrtc_create_rtcservice_user

config_webrtc_upload_cs_user:
  cmd.run:
    - name: curl --fail -k -X PUT -d @- {{ base_path }}/rtc/cs/{{ rtc_acc_name }}?token={{consul_token }} <<< {{rtc_serv_user }}
    - onlyif: |
        [ "{{ hostname }}.{{ domain }}:27017" == $({{ mongo_exe }} localhost:27017/maestro --ssl --sslAllowInvalidCertificates --quiet --eval "db.isMaster().primary") ] ||
        [ "{{ hostname }}:27017" == $({{ mongo_exe }} localhost:27017/maestro --ssl --sslAllowInvalidCertificates --quiet --eval "db.isMaster().primary") ]
    - require:
      - config_webrtc_create_serv_key
      - config_webrtc_create_rtcservice_user

config_webrtc_run_serv_acc_mongo_script:
  cmd.run:
    - name: sh {{ utils_dir }}/{{ run_hotfix }} {{ hotfixes_dir }}/{{ mongo_serv_acc }}
    - runas: {{ user }}
    - onlyif: |
        [ "{{ hostname }}.{{ domain }}:27017" == $({{ mongo_exe }} localhost:27017/maestro --ssl --sslAllowInvalidCertificates --quiet --eval "db.isMaster().primary") ] ||
        [ "{{ hostname }}:27017" == $({{ mongo_exe }} localhost:27017/maestro --ssl --sslAllowInvalidCertificates --quiet --eval "db.isMaster().primary") ]
    - require:
      - config_webrtc_create_serv_key
      - config_webrtc_create_rtcservice_user
{% endif %}
{% endif %}
