{% from 'common/env_vars.sls' import pod_config,env,stype,hostname,domain,user,zk_quorum %}

{% set wenger_dir = '/data/utils' %}
{% set password = salt['grains.get']('admin_pw') %}

{% if stype == 'mongo' or 'mongo' in stype %} #{
create_datahose_user:
  cmd.run:
    - name: ./sbin/wenger.sh create-individual-account -accountName datahose -password {{password}} -entitlements canCreateDatahose,canReadDatahose
    - cwd: {{ wenger_dir }}
    - user: {{ user }}
    - env:
      - ZKADDRESS: {{ zk_quorum }}
      - KEYSTORE: {{ wenger_dir }}/certs/tomcat.keystore
      - TRUSTSTORE: {{ wenger_dir }}/certs/tomcat.keystore
      - MOCK_DIRECTORY: ''
{% endif %}

