{#
 # Description
 #  - this state uses wenger to bootstrap/create mongo entities
 #  - this state is critical and we "failhard" if there is any error
 #  - this is because any related states would likely not work without mongo entities
-#}

{% from 'common/env_vars.sls' import env,old_pod,pod_id,pod_eid,pod_region,pod_defaults,pod_config,hostname,domain,stype,user,group %}

{% set mongo_exe = '/opt/mongo/bin/mongo' %}

{% set wenger_user = user %}
{% set wenger_group = group %}
{% set wenger_dir = '/data/utils' %}

{% set user = 'mongod' %}
{% set group = 'mongod' %}


{% set zk_list = salt['grains.get']('zookeepers', '') %}
{% set separator = '.' + domain + ':2181,' %}
{% set zk_quorum = zk_list|join(separator) + '.' + domain + ':2181' %}

{% set admin_email = salt['pillar.get'](pod_config + ':admin_email', 'admin@symphony.com') %}
{% set admin_pw = salt['pillar.get'](pod_config + ':admin_pw', 'password') %}
{% set admin_company_id = salt['pillar.get'](pod_config + ':admin_company_id', 'admin@symphony.com') %}
{% set twitter_provider_pw = salt['pillar.get'](pod_config + ':twitter_pw', 'password') %}

{% set eula = salt['pillar.get'](pod_defaults + ':eula') %}
{% set eula = salt['pillar.get'](pod_config + ':eula', eula) %}
{% if salt['grains.get']('eula') %}
{% set eula = salt['grains.get']('eula', eula) %}
{% endif %}
{% if eula is not defined or eula == 'na' %}
{% set eula = 'trial' %}
{% endif %}

{% set pubnub_publish_key = salt['pillar.get'](pod_config + ':pubnub_publish_key') %}
{% if pubnub_publish_key is not defined or pubnub_publish_key == '' %}
{% set pubnub_publish_key = salt['pillar.get'](pod_defaults + ':pubnub_publish_key') %}
{% endif %}

{% set pubnub_subscribe_key = salt['pillar.get'](pod_config + ':pubnub_subscribe_key') %}
{% if pubnub_subscribe_key is not defined or pubnub_subscribe_key == '' %}
{% set pubnub_subscribe_key = salt['pillar.get'](pod_defaults + ':pubnub_subscribe_key') %}
{% endif %}

{% set mock_directory = '' %}
{% set dir_base_uri = salt['pillar.get'](pod_config + ':dir_base_uri') %}
{% if dir_base_uri == 'OFF.symphony.com' %}
{% set mock_directory = 'TRUE' %}
{% endif %}


{# safe to run on all mongo instances since we check which one is the master in the onlyif clause #}
{% if stype == 'mongo' or 'mongo' in stype %} #{

mongo_create_entities_test1:
  cmd.run:
    - name: echo pod_config is {{ pod_config }}

mongo_create_entities_test2:
  cmd.run:
    - name: echo pod_id is {{ pod_id }}

mongo_create_entities_test3:
  cmd.run:
    - name: echo user is {{ user }}

mongo_create_entities_test4:
  cmd.run:
    - name: echo zkaddress is {{ zk_quorum }}

mongo_create_entities_test5:
  cmd.run:
    - name: echo admin_email is {{ admin_email }}

mongo_create_entities_test6:
  cmd.run:
    - name: echo admin_pw is {{ admin_pw }}

mongo_create_entities_test7:
  cmd.run:
    - name: echo admin_company_id is {{ admin_company_id }}

mongo_create_entities_test8:
  cmd.run:
    - name: echo twitter_provider_pw is {{ twitter_provider_pw }}

mongo_create_entities_test9:
  cmd.run:
    - name: echo eula is {{ eula }}

mongo_create_entities_mongo_dir:
  file.directory:
    - name: /data/mongo
    - user: {{ user }}
    - group: {{ group }}
    - dir_mode: 755

mongo_create_entities_bootstrap_conf:
  file.managed:
    - name: {{ wenger_dir }}/bootstrap/bootstrap.json
    - source: salt://mongo/files/bootstrap_{{ eula }}.jinja
    - user: {{ wenger_user }}
    - group: {{ wenger_group }}
    - mode: 755
    - template: jinja
    - defaults:
        old_pod: {{ old_pod }}
        pod_id: {{ pod_id }}
        pod_eid: {{ pod_eid }}
        admin_company_id: {{ admin_company_id }}
        admin_email: {{ admin_email }}
        admin_pw: {{ admin_pw }}
        twitter_provider_pw: {{ twitter_provider_pw }}
        pubnub_publish_key: {{ pubnub_publish_key }}
        pubnub_subscribe_key: {{ pubnub_subscribe_key }}

mongo_create_entities_exe:
  cmd.run:
    - name: ./sbin/wenger.sh  mongo-bootstrap -keyStoreLocation={{ wenger_dir }}/certs/tomcat.truststore
    - cwd: {{ wenger_dir }}
    - env:
      - ZKADDRESS: {{ zk_quorum }}
      - KEYSTORE: {{ wenger_dir }}/certs/blank.keystore
      - TRUSTSTORE: {{ wenger_dir }}/certs/tomcat.truststore
      - MOCK_DIRECTORY: {{ mock_directory }}
      - VMARGS: ' -Dcom.symphony.hazelcast.serverConfigFileName=hazelcast-local.xml -Dcom.symphony.hazelcast.clientEnabled=false '

    - failhard: True
    - onlyif: |
        [ "{{ hostname }}.{{ domain }}:27017" == $({{ mongo_exe }} $(hostname):27017/maestro --ssl --sslAllowInvalidCertificates  --quiet --eval "db.isMaster().primary") ] ||
        [ "{{ hostname }}:27017" == $({{ mongo_exe }} $(hostname):27017/maestro --ssl --sslAllowInvalidCertificates --quiet --eval "db.isMaster().primary") ]

mongo_create_entities_symphony_log:
  file.managed:
    - name: {{ wenger_dir }}/logs/symphony.log
    - user: {{ user }}
    - group: {{ group }}
    - mode: 666
    - replace: False

{% endif %} #}
