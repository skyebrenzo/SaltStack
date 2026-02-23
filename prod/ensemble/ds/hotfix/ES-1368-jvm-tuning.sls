{% set user = pillar['ensemble']['ds']['user'] %}
{% set group = pillar['ensemble']['ds']['group'] %}
{% set bin_dir = pillar['ensemble']['ds']['bin_dir'] %}
{% set install_dir = pillar['ensemble']['ds']['install_dir'] %}
{% set ldap_port = pillar['ensemble']['ds']['ldap_port'] %}
{% set base_dn = pillar['ensemble']['ds']['base_dn'] %}
{% set keystore = pillar['ensemble']['ds']['keystore'] %}


ES_1368_jvm_tuning_dsjavaproperties:
  cmd.run:
   - name: ./dsjavaproperties --initialize --jvmTuningParameter AGGRESSIVE
   - user: {{ user }}
   - cwd: {{ bin_dir }}/bin

ES_1368_jvm_tuning_restart_unboundid:
  cmd.run:
    - name: systemctl restart unboundid-ds
    - require:
        - cmd: ES_1368_jvm_tuning_dsjavaproperties

ES_1368_jvm_tuning_ps:
  cmd.run:
    - name: ps -ef | grep java | grep Xms20g

ES_1368_jvm_tuning_database_cache:
  cmd.run:
    - name: grep 'The database cache now holds' /data/unboundid-ds/logs/server.out

