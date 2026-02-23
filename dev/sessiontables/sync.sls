{% from 'common/env_vars.sls' import zk_quorum %}
{% set wenger_dir = '/data/utils' %}

ensemble_ds_wenger:
  cmd.run:
    - name: ./sbin/wenger.sh sync-session-tables {{ zk_quorum }} false
    - cwd: {{ wenger_dir }}
    - env:
      - KEYSTORE: {{ wenger_dir }}/certs/blank.keystore
      - TRUSTSTORE: {{ wenger_dir }}/certs/tomcat.truststore

