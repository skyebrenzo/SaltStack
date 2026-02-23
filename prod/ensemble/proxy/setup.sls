{% from 'ensemble/common/env_vars.sls' import dir_root_pw,dir_proxy_pw,keystore_pw %}

{% set user = pillar['ensemble']['proxy']['user'] %}
{% set group = pillar['ensemble']['proxy']['group'] %}
{% set bin_dir = pillar['ensemble']['proxy']['bin_dir'] %}
{% set install_dir = pillar['ensemble']['proxy']['install_dir'] %}
{% set conf_dir = pillar['ensemble']['proxy']['conf_dir'] %}
{% set ldap_port = pillar['ensemble']['proxy']['ldap_port'] %}
{% set base_dn = pillar['ensemble']['proxy']['base_dn'] %}
{% set base_dn_munge = base_dn.replace('=','_').replace(',','_') %}
{% set keystore = install_dir + '/config/symphony-keystore' %}

{% set host = grains['host'] %}
{% set region_short = host.split('-')[2] %}
{% set pod = grains['pod'] %}
{% set env = grains['env'] %}

{% set ds_host = host.replace("ensrapi", "ensds") %}

ensemble_proxy_setup_symphony_keystore_file:
  file.managed:
    - name:  {{ keystore }}
    - source: salt://_a_binaries/certs/wildcard_new/tomcat.keystore
    - user: {{ user }}
    - group: {{ group }}
    - mode: 440

ensemble_proxy_setup:
  cmd.run:
    - name: >
          ./setup --cli --no-prompt --rootUserPassword '{{ dir_root_pw }}'
          --acceptLicense --ldapPort {{ ldap_port }}
          --script-friendly --enableStartTLS
          --useJavaKeystore '{{ keystore }}' --keyStorePassword '{{ keystore_pw }}'
          --useJavaTrustStore '{{ keystore }}' --trustStorePassword '{{ keystore_pw }}'
          --certNickname tomcat
    - runas: {{ user }}
    - cwd: {{ bin_dir }}

ensemble_proxy_cfg_dsconfig_manage:
  file.managed:
    - name: {{ conf_dir }}/proxy-cfg.dsconfig
    - source: salt://ensemble/proxy/files/proxy-cfg.dsconfig
    - user: {{ user }}
    - group: {{ group }}
    - mode: 640
    - template: jinja
    - defaults:
        ds_host: {{ ds_host }}.symphony.com
        ldap_port: {{ ldap_port }}
        base_dn:  {{ base_dn }}
        base_dn_munge: {{ base_dn_munge }}
        pod: {{ pod }}
        env: {{ env }}
        dir_proxy_pw: {{ dir_proxy_pw }}


ensemble_proxy_dsconfig_batch_run:
  cmd.run:
    - name: >
          ./dsconfig --no-prompt --bindPassword '{{ dir_root_pw }}' --port {{ ldap_port }}
          --batch-file  {{ conf_dir }}/proxy-cfg.dsconfig
    - runas: {{ user }}
    - cwd: {{ bin_dir }}/bin
    - require:
      - cmd: ensemble_proxy_setup
