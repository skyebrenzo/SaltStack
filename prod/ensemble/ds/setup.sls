{% from 'ensemble/common/env_vars.sls' import dir_root_pw%}

{% set user = pillar['ensemble']['ds']['user'] %}
{% set group = pillar['ensemble']['ds']['group'] %}
{% set bin_dir = pillar['ensemble']['ds']['bin_dir'] %}
{% set install_dir = pillar['ensemble']['ds']['install_dir'] %}
{% set ldap_port = pillar['ensemble']['ds']['ldap_port'] %}
{% set base_dn = pillar['ensemble']['ds']['base_dn'] %}


ensemble_ds_setup:
  cmd.run:
    - name: >
          ./setup --cli --no-prompt --rootUserPassword '{{ dir_root_pw }}'
          --baseDN '{{ base_dn }}' --acceptLicense --ldapPort {{ ldap_port }}
          --primeDB  --addBaseEntry --script-friendly 
          --doNotStart
          --jvmTuningParameter AGGRESSIVE
    - runas: {{ user }}
    - cwd: {{ bin_dir }}
    - onlyif: "[ ! -d {{ install_dir }}/db/userRoot ]"
    - env:
      - TERM: 'vt100'
