{% from 'common/env_vars.sls' import env,stype,pod_defaults,pod_config %}

{% from 'infra/security/assets/inc.sls' import security_apps_dir %}
{% from 'infra/security/assets/services/tomcat/inc.sls' import truststore_pw, keystore_pw, symphony_pki_wildcard %}

{% set xpod_dir              = '/data/xpod' %}
{% set user = 'xpod' %}
{% set group = 'xpod' %}

{% set service_kafka_vers = salt['pillar.get'](pod_defaults + ':service_kafka_vers') %}
{% set service_kafka_vers = salt['pillar.get'](pod_config + ':service_kafka_vers',service_kafka_vers) %}
{% set kafka_truststore   = xpod_dir + '/config/tomcat.truststore' %}
{% set kafka_keystore     = kafka_truststore %}
{% if service_kafka_vers.startswith('1:0.8') %}
{% set kafka_keystore      = xpod_dir + '/config/client.keystore' %}
{% endif %}
{% set kafka_keystore_pw   = keystore_pw %}
{% set kafka_truststore_pw = truststore_pw %}
{% set use_vault = salt['pillar.get'](pod_defaults + ':vault:enable:xpod', False) %}

{% if stype == 'xpod' or 'xpod' in stype %} #{

symphony_xpod_config_chown_xpod_dir:
  file.directory:
    - name:  {{ xpod_dir }}
    - user: {{ user }}
    - group: {{ group }}
    - mode: 755
    - makedirs: True
{% if use_vault  %}
symphony_xpod_install_kafka_cert:
  vault_file.managed:
    - name: {{ xpod_dir }}/config/client.keystore
    #- source: salt://_a_binaries/certs/{{ security_apps_dir }}/tomcat/symphony_self_signed_wildcard.jks
    - vault_path: {{ salt['certs_vault.get_cert_vault_path'](symphony_pki_wildcard) }}
    - vault_key:
        cert: cert
        ca_chain: ca_chain
        private_key: key
    - output: jks
    - jks_name: symphony_self_signed_{{ env }}
    - jks_passphrase: {{ keystore_pw }}
    - user: {{ user }}
    - group: {{ group }}
    - mode: 640

symphony_xpod_install_tomcat_cert:
  vault_file.managed:
    - name: {{ xpod_dir }}/config/tomcat.keystore
    #- source: salt://_a_binaries/certs/{{ security_apps_dir }}/tomcat/symphony_self_signed_wildcard.jks
    - vault_path: {{ salt['certs_vault.get_cert_vault_path'](symphony_pki_wildcard) }}
    - vault_key:
        cert: cert
        ca_chain: ca_chain
        private_key: key
    - output: jks
    - jks_name: symphony_self_signed_{{ env }}
    - jks_passphrase: {{ truststore_pw }}
    - user: {{ user }}
    - group: {{ group }}
    - mode: 640

symphony_xpod_install_tomcat_truststore:
  vault_file.managed:
    - name: {{ xpod_dir }}/config/tomcat.truststore
    - vault_path: {{ salt['certs_vault.get_cert_vault_path']('tomcat') }}
    - vault_key: jks_truststore_b64
    - encoding: base64
    - user: {{ user }}
    - group: {{ group }}
    - mode: 400
{% if symphony_pki_wildcard != "symphony_self_signed_wildcard_pem" %}
    - replace: false
{% endif %}

{% if symphony_pki_wildcard != "symphony_self_signed_wildcard_pem" %}
xpod_config_tomcat_truststore_entry_network:
  certs_jks.manage_trusted_cert_entries:
    - name: "{{ xpod_dir }}/config/tomcat.truststore:symphony_pki_network_{{ env }}"
    - cert_name: {{ symphony_pki_wildcard }}
    - jks_path: {{ xpod_dir }}/config/tomcat.truststore
    - jks_alias_name: symphony_pki_network_{{ env }}
    {# - pod_name:  #}
    - passphrase: {{ truststore_pw }}
    - CN: Symphony Root CA
{% endif %}

{% else %}
symphony_xpod_install_kafka_cert:
  file.managed:
    - name: {{ xpod_dir }}/config/client.keystore
    - source: salt://_a_binaries/certs/{{ security_apps_dir }}/tomcat/symphony_self_signed_wildcard.jks
    - user: {{ user }}
    - group: {{ group }}
    - mode: 400

symphony_xpod_install_tomcat_cert:
  file.managed:
    - name: {{ xpod_dir }}/config/tomcat.keystore
    - source: salt://_a_binaries/certs/{{ security_apps_dir }}/tomcat/symphony_self_signed_wildcard.jks
    - user: {{ user }}
    - group: {{ group }}
    - mode: 400

symphony_xpod_install_tomcat_truststore:
  file.managed:
    - name: {{ xpod_dir }}/config/tomcat.truststore
    - source: salt://_a_binaries/certs/{{ security_apps_dir }}/tomcat/tomcat.truststore
    - user: {{ user }}
    - group: {{ group }}
    - mode: 400

{% endif %}

symphony_xpod_kafka_sec_props:
  file.managed:
    - name: {{ xpod_dir }}/config/client.security.properties
    - source: salt://xpod/files/xpod_kafka_client_sec_props.jinja
    - user: {{ user }}
    - group: {{ group }}
    - template: jinja
    - defaults:
        keystore: {{ kafka_keystore }}
        truststore: {{ kafka_truststore }}
        keystore_pw: {{ kafka_keystore_pw }}
        truststore_pw: {{ kafka_truststore_pw }}

{% endif %} #}
