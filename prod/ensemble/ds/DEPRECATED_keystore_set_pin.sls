{% from 'ensemble/common/env_vars.sls' import dir_root_pw, keystore_pw %}

{% set user = pillar['ensemble']['ds']['user'] %}
{% set group = pillar['ensemble']['ds']['group'] %}
{% set bin_dir = pillar['ensemble']['ds']['bin_dir'] %}
{% set install_dir = pillar['ensemble']['ds']['install_dir'] %}
{% set ldap_port = pillar['ensemble']['ds']['ldap_port'] %}
{% set bind_dn = pillar['ensemble']['ds']['bind_dn'] %}
{% set keystore = pillar['ensemble']['ds']['keystore'] %}

include:
  - ensemble.ds.start

ensemble_ds_keystore_set_pin:
  cmd.run:
    - name: >
        ./dsconfig set-key-manager-provider-prop
        --useNoSecurity
        --hostname localhost --port {{ ldap_port }}
        --bindDN "{{ bind_dn }}" --bindPassword "{{ dir_root_pw }}"
        --provider-name JKS
        --set 'key-store-pin:{{ keystore_pw }}'
        --applyChangeTo single-server
        --no-prompt
    - runas: {{ user }}
    - cwd: {{ bin_dir }}/bin
    - env:
      - TERM: 'vt100'
    - require:
      - sls: ensemble.ds.start

ensemble_ds_truststore_set_pin:
  cmd.run:
    - name: >
        ./dsconfig set-trust-manager-provider-prop
        --useNoSecurity
        --hostname localhost --port {{ ldap_port }}
        --bindDN "{{ bind_dn }}" --bindPassword "{{ dir_root_pw }}"
        --provider-name JKS
        --set 'trust-store-pin:{{ keystore_pw }}'
        --applyChangeTo single-server
        --no-prompt
    - runas: {{ user }}
    - cwd: {{ bin_dir }}/bin
    - env:
      - TERM: 'vt100'
    - require:
      - sls: ensemble.ds.start
