{# run to collect support data on ENS node #}

{% from 'ensemble/common/env_vars.sls' import dir_root_pw,dir_admin_pw %}
{% set ldap_port = pillar['ensemble']['ds']['ldap_port'] %}
{% set bind_dn = pillar['ensemble']['ds']['bind_dn'] %}
{% set host  = grains['fqdn'] %}

collect_unbound_data:
  cmd.script:
    - source: salt://ensemble/ds/files/collect_unbound_data.sh
    - cwd: /tmp/
    - template: jinja
    - defaults:
        dir_root_pw: {{ dir_root_pw }}
        dir_admin_pw: {{ dir_admin_pw }}
        bind_dn: {{ bind_dn }}
        ldap_port: {{ ldap_port }}
        host: {{ host }}
