{% from 'common/env_vars.sls' import zk_quorum %}
{% set wenger_dir = '/data/utils' %}
{% set dry_run = salt['pillar.get']('dry_run', 'true') %}

# This is a one-time hotfix run ES-3088
# https://perzoinc.atlassian.net/wiki/display/DIR/Remove+Private+Pod+Connection+Bypass

# https://perzoinc.atlassian.net/wiki/display/SBE/establish-bypassed-connections
# DRY-RUN example:
# salt sym-ens2-dev-ause1-all state.sls ensemble.ds.bypass_connections saltenv=dev
# UPDATE DATABASE example:
# salt sym-ens2-dev-ause1-all state.sls ensemble.ds.bypass_connections pillar="{'dry_run':'false'}" saltenv=dev

ensemble_ds_bypass_connections:
  cmd.run:
    - name: ./sbin/wenger.sh establish-bypassed-connections {{ zk_quorum }} {{ dry_run }}
    - cwd: {{ wenger_dir }}
    - env:
      - KEYSTORE: {{ wenger_dir }}/certs/tomcat.keystore
      - TRUSTSTORE: {{ wenger_dir }}/certs/tomcat.keystore

