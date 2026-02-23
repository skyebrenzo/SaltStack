{% from 'ensemble/common/env_vars.sls' import dir_root_pw,dir_admin_pw %}

{% set user = pillar['ensemble']['ds']['user'] %}
{% set group = pillar['ensemble']['ds']['group'] %}
{% set bin_dir = pillar['ensemble']['ds']['bin_dir'] %}
{% set install_dir = pillar['ensemble']['ds']['install_dir'] %}
{% set admin_uid = pillar['ensemble']['ds']['admin_uid'] %}
{% set ldap_port = pillar['ensemble']['ds']['ldap_port'] %}
{% set replication_port = pillar['ensemble']['ds']['replication_port'] %}
{% set base_dn = pillar['ensemble']['ds']['base_dn'] %}
{% set bind_dn = pillar['ensemble']['ds']['bind_dn'] %}

{% set host  = grains['fqdn'] %}

{% set host  = grains['fqdn'] %}
{% set host1 = host.replace("ensds2", "ensds1") %}
{% set host2 = host.replace("ensds1", "ensds2") %}

{% for h in [host1, host2] %}
ensemble_ds_replication_state_global_configuration_server_group_check_{{ h }}:
  cmd.run:
    - name: >
        ./dsconfig get-global-configuration-prop
        --hostname {{ h }}
        --port {{ ldap_port }}
        --bindDN '{{ bind_dn }}'
        --bindPassword '{{ dir_root_pw }}'
        --property configuration-server-group
        --no-prompt | grep replication-servers
    - runas: {{ user }}
    - cwd: {{ bin_dir }}/bin
    - env:
      - TERM: 'vt100'

{% endfor %}

ensemble_ds_replication_status_check:
  cmd.run:
    - name: >
        ./dsreplication status
        --hostname {{ host }}
        --port {{ ldap_port }}
        --adminPassword '{{ dir_admin_pw }}'
        --no-prompt  |  grep 'Replication Status for {{ base_dn }}: Enabled'
    - runas: {{ user }}
    - cwd: {{ bin_dir }}/bin
    - env:
      - TERM: 'vt100'

ensemble_ds_replication_status_info:
  cmd.run:
    - name: >
        ./dsreplication status
        --hostname {{ host }}
        --port {{ ldap_port }}
        --adminPassword '{{ dir_admin_pw }}'
        --no-prompt
    - runas: {{ user }}
    - cwd: {{ bin_dir }}/bin
    - env:
      - TERM: 'vt100'
