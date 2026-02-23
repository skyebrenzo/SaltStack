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
{% set host1 = host.replace("ensds2", "ensds1") %}
{% set host2 = host.replace("ensds1", "ensds2") %}

ensemble_ds_replication_enable:
  cmd.run:
    - name: >
          ./dsreplication enable
          --host1 {{ host1 }}
          --port1 {{ ldap_port }}
          --bindDN1 '{{ bind_dn }}'
          --bindPassword1 '{{ dir_root_pw }}'
          --replicationPort1 {{ replication_port }}
          --host2 {{ host2 }}
          --port2 {{ ldap_port }}
          --bindDN2 '{{ bind_dn }}'
          --bindPassword2 '{{ dir_root_pw }}'
          --replicationPort2 {{ replication_port }}
          --baseDN '{{ base_dn }}'
          --adminUID '{{ admin_uid }}'
          --adminPassword '{{ dir_admin_pw }}'
          --no-prompt
    - runas: {{ user }}
    - cwd: {{ bin_dir }}/bin
    - unless: >
        ./dsreplication status
        --hostname {{ host }}
        --port {{ ldap_port }}
        --adminPassword '{{ dir_admin_pw }}'
        --no-prompt | grep 'Replication Status for {{ base_dn }}: Enabled'

{% for h in [host1, host2] %}
ensemble_ds_replication_enable_set_global_configuration_server_group_{{ h }}:
  cmd.run:
    - name: >
        ./dsconfig set-global-configuration-prop
        --hostname {{ h }}
        --port {{ ldap_port }}
        --bindDN '{{ bind_dn }}'
        --bindPassword '{{ dir_root_pw }}'
        --set configuration-server-group:replication-servers
        --no-prompt
        --applyChangeTo single-server
    - runas: {{ user }}
    - cwd: {{ bin_dir }}/bin
    - unless: >
        ./dsconfig get-global-configuration-prop
        --hostname {{ h }}
        --port {{ ldap_port }}
        --bindDN '{{ bind_dn }}'
        --bindPassword '{{ dir_root_pw }}'
        --property configuration-server-group
        --no-prompt | grep replication-servers
{% endfor %}

ensemble_ds_replication_enable_status_check:
  cmd.run:
    - name: >
        ./dsreplication status
        --hostname {{ host }}
        --port {{ ldap_port }}
        --adminPassword '{{ dir_admin_pw }}'
        --no-prompt | grep 'Replication Status for {{ base_dn }}: Enabled'
    - runas: {{ user }}
    - cwd: {{ bin_dir }}/bin

ensemble_ds_replication_enable_status:
  cmd.run:
    - name: >
        ./dsreplication status
        --hostname {{ host }}
        --port {{ ldap_port }}
        --adminPassword '{{ dir_admin_pw }}'
        --no-prompt
    - runas: {{ user }}
    - cwd: {{ bin_dir }}/bin




