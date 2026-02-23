{% from 'common/env_vars.sls' import pod_config,env,stype,hostname,domain,user,zk_quorum %}

{% set wenger_dir = '/data/utils' %}

{% set mongo_exe = '/opt/mongo/bin/mongo' %}

{% set shared_key = salt['pillar.get'](pod_config + ':keymanager_pw') %}

{% if domain is defined and domain != '' %}
{% set pod_domain_arg = '-podDomain' + domain %}
{% else %}
{% set pod_domain_arg = '' %}
{% endif %}

{% if stype == 'mongo' or 'mongo' in stype %} #{

{% if shared_key is defined and shared_key != '' %}
keymanager_account:
  cmd.run:
    - name: ./sbin/wenger.sh service-account -accountName keymanager -accountType KEY_MANAGER -sharedKey '{{ shared_key }}' {{ pod_domain_arg }}
    - cwd: {{ wenger_dir }}
    - user: {{ user }}
    - env:
      - ZKADDRESS: {{ zk_quorum }}
      - KEYSTORE: {{ wenger_dir }}/certs/tomcat.keystore
      - TRUSTSTORE: {{ wenger_dir }}/certs/tomcat.keystore
      - MOCK_DIRECTORY: ''
{% endif %}

{% endif %}

