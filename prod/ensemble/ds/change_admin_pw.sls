#-----------------------------------------------------------------
# Usage:
#  update  dir_admin_pw in pillars
#  set pillar="{'dir_admin_pw_old': 'xxxx'}" on command line
#
#--------------------------------------------------------------------
{% from 'ensemble/common/env_vars.sls' import dir_root_pw,dir_admin_pw %}
{% set dir_admin_pw_old = pillar['dir_admin_pw_old'] %}

{% set ldap_port = pillar['ensemble']['ds']['ldap_port'] %}
{% set bind_dn = pillar['ensemble']['ds']['bind_dn'] %}
{% set admin_dn = pillar['ensemble']['ds']['admin_dn'] %}
{% set user = pillar['ensemble']['ds']['user'] %}
{% set bin_dir = pillar['ensemble']['ds']['bin_dir'] %}

ensemble_ds_change_admin_pw:
  cmd.run:
    - name: >
          ./ldappasswordmodify
          --hostname localhost
          --port {{ ldap_port }}
          --bindDN  '{{ bind_dn }}'
          --bindPassword '{{ dir_root_pw}}'
          --authzID '{{ admin_dn }}'
          --currentPassword '{{ dir_admin_pw_old }}'
          --newPassword '{{ dir_admin_pw }}'
    - runas: {{ user }}
    - cwd: {{ bin_dir }}/bin
    - env:
      - TERM: 'vt100'

