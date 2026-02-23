{% from 'agent/inc.sls' import agent_cert_pw,deploy_agent,agentservice_public_rsa, ceservice_public_rsa, install_keymanager, mongo_master %}

#ESDS-641 - step 5 - register public_key to mongo
{% from 'common/env_vars.sls' import pod_config,env,stype,hostname,domain %}
{% set mongo_exe = '/opt/mongo/bin/mongo maestro --ssl --sslAllowInvalidCertificates --quiet' %}
{% set mongo_buffer_file = '/tmp/rsa_mongo.js' %}
{% set user = 'mongod' %}
{% set group = 'mongod' %}

# killswitch, we won't touch mongo if we do not install KM. alias: KM onprem
{% if install_keymanager == false %}
agent_provision_rsa_echo1:
  cmd.run:
    - name: echo 'KILLWITCH Engaged KM is onprem, we dont touch mongo'

  {% elif install_keymanager == true %}

prepare_mongo_rsa_injection:
  file.managed:
    - name: {{ mongo_buffer_file }}
    - user: {{ user }}
    - group: {{ group }}
    - mode: 600
    - source: salt://agent/files/mongo_rsa_keys.js.jinja
    - template: jinja
    - defaults:
        agentservice_key: {{ agentservice_public_rsa }}
        ceservice_key: {{ ceservice_public_rsa }}
    - require_in:
      - cmd: agent_rsa_update_mongo_user_properties
    - onlyif: |
        [ "{{ hostname }}.{{ domain }}:27017" == {{ mongo_master }} ] ||
        [ "{{ hostname }}:27017" == {{ mongo_master }} ]

agent_rsa_update_mongo_user_properties:
  cmd.run:
    - name: {{ mongo_exe }} {{ mongo_buffer_file }}
    - onlyif: |
        [ "{{ hostname }}.{{ domain }}:27017" == {{ mongo_master }} ] ||
        [ "{{ hostname }}:27017" == $({{ mongo_exe }} --eval "db.isMaster().primary" | grep 27017) ]

  {% else %}

agent_provision_rsa_echo1:
  cmd.run:
    - name: echo 'WARN: cannot defined if KM is onprem or oncloud'

{% endif %}

