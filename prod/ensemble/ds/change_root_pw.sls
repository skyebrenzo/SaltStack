#-----------------------------------------------------------------
# Usage:
#  update  dir_root_pw in pillars
  #  set pillar="{'dir_root_pw_old': 'xxxx'}" on command line
#
# If you loose the root password
#    encode-password -s SSHA512 -c newpassword
#    systemctl stop unboundid-ds
#    vi /data/unboundid-ds/config/config.ldif
#    replace SSHA512 hash
#       dn: cn=Directory Manager,cn=Root DNs,cn=config
#       objectClass: person
#       objectClass: organizationalPerson
#       objectClass: inetOrgPerson
#       objectClass: top
#       objectClass: ds-cfg-root-dn-user
#       userpassword: {SSHA512}e1N8lorBIdDPtPFRAwOn5d8hLmHHU4NYc4NV
#   systemctl start unboundid-ds
#--------------------------------------------------------------------
{% from 'ensemble/common/env_vars.sls' import dir_root_pw %}
{% set dir_root_pw_old = pillar['dir_root_pw_old'] %}

{% set ldap_port = pillar['ensemble']['ds']['ldap_port'] %}
{% set bind_dn = pillar['ensemble']['ds']['bind_dn'] %}
{% set root_dn = pillar['ensemble']['ds']['root_dn'] %}
{% set user = pillar['ensemble']['ds']['user'] %}
{% set bin_dir = pillar['ensemble']['ds']['bin_dir'] %}

ensemble_ds_change_root_pw:
  cmd.run:
    - name: >
          ./ldappasswordmodify
          -h localhost
          -p {{ ldap_port }}
          -D '{{ bind_dn }}'
          -w '{{ dir_root_pw_old }}'
          -a '{{ root_dn }}'
          -c '{{ dir_root_pw_old }}'
          -n '{{ dir_root_pw }}'
    - runas: {{ user }}
    - cwd: {{ bin_dir }}/bin
    - env:
      - TERM: 'vt100'

