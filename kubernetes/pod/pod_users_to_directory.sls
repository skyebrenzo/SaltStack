{% from 'common/env_vars.sls' import zk_quorum,dir_mocked %}
{% set wenger_dir = '/data/utils' %}

pod-users-to-directory_dir_mocked:
  cmd.run:
    - name: "echo dir_mocked {{ dir_mocked }}"

{% if dir_mocked != True  %}

# https://perzoinc.atlassian.net/wiki/display/SBE/pod-users-to-directory
pod-users-to-directory_exec:
  cmd.run:
    - name: ./sbin/wenger.sh pod-users-to-directory {{ zk_quorum }} false
    - cwd: {{ wenger_dir }}
    - env:
      - KEYSTORE: {{ wenger_dir }}/certs/tomcat.keystore
      - TRUSTSTORE: {{ wenger_dir }}/certs/tomcat.keystore
      - ZKADDRESS: {{ zk_quorum }}

{% endif %}

