{% from 'common/env_vars.sls' import zk_quorum %}
{% set wenger_dir = '/data/utils' %}

# https://perzoinc.atlassian.net/wiki/display/SBE/pod-users-to-directory
ensemble_ds_wenger:
  cmd.run:
    - name: ./sbin/wenger.sh pod-users-to-directory {{ zk_quorum }} false
    - cwd: {{ wenger_dir }}
    - env:
      - KEYSTORE: {{ wenger_dir }}/certs/blank.keystore
      - TRUSTSTORE: {{ wenger_dir }}/certs/tomcat.truststore

