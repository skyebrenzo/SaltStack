{% from 'ensemble/common/env_vars.sls' import dir_root_pw %}

{% set user = pillar['ensemble']['ds']['user'] %}
{% set bin_dir =  pillar['ensemble']['ds']['bin_dir'] %}
{% set base_dn =  pillar['ensemble']['ds']['base_dn'] %}
{% set bind_dn =  pillar['ensemble']['ds']['bind_dn'] %}
{% set ldap_port = pillar['ensemble']['ds']['ldap_port'] %}

{% set dbtest = './dbtest list-index-status --backendid userRoot' %}

ensemble_ds_hot_fix_DIR_1300_RebuildIndex:
  cmd.run:
    - name: |
        for i in $( {{ dbtest }} --basedn {{ base_dn }} | grep NEW | awk '{ print $1 '})
        do
          echo "------ $i -------"
          ./rebuild-index -p {{ ldap_port }} --bindDN '{{ bind_dn }}' --bindPassword '{{ dir_root_pw }}' --baseDN '{{ base_dn }}' --index $i --task
        done
    - user: {{ user }}
    - cwd: {{ bin_dir }}/bin
    - env:
      - TERM: 'vt100'
