
{% from 'infra/security/assets/services/tomcat/inc.sls' import truststore_pw, keystore_pw %}
{% from 'common/env_vars.sls' import pod_defaults %}
{% from 'common/provider_vmargs.sls'                    import provider_vmargs %}

{% set wenger_user = 'root' %}
{% set wenger_group = 'root' %}

{% set wenger_dir = '/data/utils' %}
{% set blank_keystore_pw = salt['pillar.get'](pod_defaults + ':blank_keystore_password') %}

{% set keystore_pw = blank_keystore_pw %}
{% set keystore      = wenger_dir + '/certs/blank.keystore' %}
{% set truststore    = wenger_dir + '/certs/tomcat.truststore' %}

wenger_sh_mt_migration:
  file.managed:
    - name: {{ wenger_dir }}/sbin/wenger.sh
    - source: salt://wenger/files/wenger_sh_migration.jinja
    - user: {{ wenger_user }}
    - group: {{ wenger_group }}
    - mode: 755
    - template: jinja
    - defaults:
        keystore: {{ keystore }}
        keystore_pw: {{ keystore_pw }}
        truststore: {{ truststore }}
        truststore_pw: {{ truststore_pw }}
        provider_vmargs: {{ provider_vmargs }}