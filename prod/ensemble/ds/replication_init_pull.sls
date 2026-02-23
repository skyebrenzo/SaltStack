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

{% if host.endswith('ensds1.symphony.com') %}
  {% set host_source = host.replace("ensds1", "ensds2") %}
{% else %}
  {% set host_source = host.replace("ensds2", "ensds1") %}
{% endif %}

ensemble_ds_replication_init_pull_backup_before_update:
  cmd.run:
    - name: {{ bin_dir }}/bin/backup_symphony update
    - runas: {{ user }}
    - env:
      - TERM: 'vt100'

ensemble_ds_replication_init_pull:
  cmd.run:
    - name: >
        ./dsreplication initialize
        --hostSource {{ host_source }}
        --portSource {{ ldap_port }}
        --hostDestination {{ host }}
        --portDestination {{ ldap_port }}
        --adminUID '{{ admin_uid }}'
        --adminPassword '{{ dir_admin_pw }}'
        --baseDN '{{ base_dn }}'
        --no-prompt
    - runas: {{ user }}
    - cwd: {{ bin_dir }}/bin
    - env:
      - TERM: 'vt100'
    - require:
      - cmd: ensemble_ds_replication_init_pull_backup_before_update

ensemble_ds_replication_init_pull_status:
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


