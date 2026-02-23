{% from 'common/env_vars.sls' import pod_config,env,stype,hostname,domain,user,group,zk_quorum %}

{% set wenger_dir = '/data/utils' %}

{% set mongo_list = salt['grains.get']('mongos', '') %}
{% set mongo_separator = domain + ':27017,' %}
{% set mongo_servers = mongo_list|join(mongo_separator) + domain + ':27017' %}
{% set mongo_exe = '/opt/mongo/bin/mongo' %}
{% set harposervice_public_rsa = salt['cmd.shell']('cat /data/mongo/harpo-rsa-key/harpo_publickey.pem | tr -d "\n"') %}

{% if stype == 'mongo' or 'mongo' in stype %} #{
create_harposervice:
  cmd.run:
    - name: ./sbin/wenger.sh service-account -accountName harposervice -accountType AGENT -displayName "Harpo%20Service" -entitlements canCreateDatahose,canReadDatahose
    - cwd: {{ wenger_dir }}
    - user: {{ user }}
    - env:
      - ZKADDRESS: {{ zk_quorum }}
      - KEYSTORE: {{ wenger_dir }}/certs/tomcat.keystore
      - TRUSTSTORE: {{ wenger_dir }}/certs/tomcat.keystore
      - MOCK_DIRECTORY: ''

{% if salt['file.file_exists']('/data/mongo/harpo-rsa-key/harpo_publickey.pem'): %}
prepare_mongo_rsa_injection:
  file.managed:
    - name: /data/bin/mongo_rsa_keys.js
    - source: salt://mongo/files/mongo_rsa_keys.js.jinja
    - user: {{ user }}
    - group: {{ group }}
    - mode: 644
    - template: jinja
    - defaults:
        harposervice_key: {{ harposervice_public_rsa }}
    - require_in:
      - cmd: rsa_update_mongo_user_properties

rsa_update_mongo_user_properties:
  cmd.run:
    - shell: /bin/bash
    - name: {{ mongo_exe }} {{ mongo_servers }}/maestro --ssl --sslAllowInvalidCertificates /data/bin/mongo_rsa_keys.js
    - failhard: True
{% endif %}

{% endif %}
