{% from 'common/env_vars.sls' import env,pod_name,pod_config,stype_list %}

{% from 'infra/security/assets/inc.sls' import security_apps_dir %}
{% set app_install_dir = '/data/tomcat' %}
{% set user = 'tomcat' %}
{% set group = 'tomcat' %}

{% from 'infra/security/assets/services/tomcat/inc.sls' import truststore_pw, keystore_pw, symphony_pki_wildcard %}
{% set pod_domain_specific_keystore_password = salt['pillar.get'](pod_config+':pod_domain_specific_keystore_password', '') %}
{% set api_key_alias            = salt['pillar.get'](pod_config + ':api_key_alias','') %}
{% set api_keystore_password    = salt['pillar.get'](pod_config + ':api_keystore_password', pod_domain_specific_keystore_password) %}
{% set customer_api_domain_cert = salt['pillar.get'](pod_config + ':enable_customer_api_domain_cert', False) %}

{% set certs_store_name = salt['pillar.get']('vault:secrets_engines:certificates:name', None) %}

{% if 'tomcat' in stype_list or 'mt-hazelcast' in stype_list %}

tomcat_certs_dir:
  file.directory:
    - name: {{ app_install_dir }}/certs/
    - user: tomcat
    - group: tomcat
    - dir_mode: 750
    - file_mode: 640

# expired 2019
tomcat_config_tomcat_support_portal_cert:
  vault_file.managed:
    - name: {{ app_install_dir }}/certs/support-portal.cert
    #- source: salt://_a_binaries/certs/{{ security_apps_dir }}/tomcat/support-portal.cert
    - vault_path: {{ salt['certs_vault.get_cert_vault_path']('support_portal') }}
    - vault_key: cert
    - user: {{ user }}
    - group: {{ group }}
    - mode: 640

# Your keystore contains 115 entries
# Alias name: symphony_prod_wildcard_full
# Entry type: trustedCertEntry
# Owner: CN=*.prod.symphony.com, EMAILADDRESS=symphony-engservices@symphony.com, OU=Engineering Services, O=Symphony Communications, L=Palo Alto, ST=California, C=US
# Issuer: EMAILADDRESS=symphony-engservices@symphony.com, CN=Symphony Intermediate Infra2 v2.0 (Prod & UAT), OU=Jedi Council, O=Symphony LLC, ST=CA, C=US
# Valid from: Fri Nov 22 04:02:37 UTC 2019 until: Mon Jul 31 04:02:37 UTC 2023
tomcat_config_tomcat_truststore:
  vault_file.managed:
    - name: {{ app_install_dir }}/certs/tomcat.truststore
    #- source: salt://_a_binaries/certs/{{ security_apps_dir }}/tomcat/tomcat.truststore
    - vault_path: {{ salt['certs_vault.get_cert_vault_path']('tomcat') }}
    - vault_key: jks_truststore_b64
    - encoding: base64
    - user: {{ user }}
    - group: {{ group }}
    - mode: 640
{% if symphony_pki_wildcard != "symphony_self_signed_wildcard_pem" %}
    - replace: false
{% endif %}


{% if symphony_pki_wildcard != "symphony_self_signed_wildcard_pem" %}
tomcat_config_tomcat_truststore_entry_network:
  certs_jks.manage_trusted_cert_entries:
    - name: "{{ app_install_dir }}/certs/tomcat.truststore:symphony_pki_network_{{ env }}"
    - cert_name: {{ symphony_pki_wildcard }}
    - jks_path: {{ app_install_dir }}/certs/tomcat.truststore
    - jks_alias_name: symphony_pki_network_{{ env }}
    {# - pod_name:  #}
    - passphrase: {{ truststore_pw}}
    - CN: Symphony Root CA
{% endif %}


# Your keystore contains 1 entry
# Alias name: dummy
# Entry type: PrivateKeyEntry
# Certificate chain length: 1
# Owner: CN=Blank, OU=Blank, O=Blank, L=Blank, ST=NY, C=US
# Issuer: CN=Blank, OU=Blank, O=Blank, L=Blank, ST=NY, C=US
# Valid from: Sat Mar 03 14:08:27 UTC 2018 until: Fri Jun 01 14:08:27 UTC 2018
tomcat_config_tomcat_blank_keystore:
  vault_file.managed:
    - name: {{ app_install_dir }}/certs/blank.keystore
    #- source: salt://_a_binaries/certs/{{ security_apps_dir }}/tomcat/blank.keystore
    - vault_path: {{ salt['certs_vault.get_cert_vault_path']('blank') }}
    - vault_key: jks_keystore_b64
    - encoding: base64
    - user: {{ user }}
    - group: {{ group }}
    - mode: 640

# Your keystore contains 1 entry
# Alias name: symphony_self_signed_prod
# Entry type: PrivateKeyEntry
# Certificate chain length: 3
# Owner: CN=*.prod.symphony.com, EMAILADDRESS=symphony-engservices@symphony.com, OU=Engineering Services, O=Symphony Communications, L=Palo Alto, ST=California, C=US
# Issuer: EMAILADDRESS=symphony-engservices@symphony.com, CN=Symphony Intermediate Infra2 v2.0 (Prod & UAT), OU=Jedi Council, O=Symphony LLC, ST=CA, C=US
tomcat_config_tomcat_symphony_self_signed_wildcard_keystore:
  vault_file.managed:
    - name: {{ app_install_dir }}/certs/symphony_self_signed_wildcard.jks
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

tomcat_config_tomcat_pod_specific_keystore:
  vault_file.managed:
    - name: {{ app_install_dir }}/certs/{{pod_name}}.jks
    #- source: salt://_a_binaries/ssl_certDB/certs_by_pod/{{pod_name}}/{{pod_name}}.jks
    - vault_path: {{ salt['certs_vault.get_cert_vault_path']('external-symphony', pod_name) }}
    - vault_key:
        cert: cert
        ca_chain: ca_chain
        private_key: key
    - output: jks
    - jks_name: {{ pod_name }}
    - jks_passphrase: {{ pod_domain_specific_keystore_password }}
    - user: {{ user }}
    - group: {{ group }}
    - mode: 640

{% if customer_api_domain_cert %}
tomcat_api_keystore:
  vault_file.managed:
    - name: {{ app_install_dir }}/certs/api.keystore
    {#- source: salt://_a_binaries/certs/{{ api_client_keystore_dir }}/{{ pod_name }}/{{ api_keystore }} #}
    - vault_path: {{ salt['certs_vault.get_cert_vault_path']('customer-api-domain-cert', pod_name) }}
    - vault_key:
        cert: cert
        ca_chain: ca_chain
        private_key: key
    - output: jks
    - jks_name: {{ api_key_alias }}
    - jks_passphrase: {{ api_keystore_password }}
    - user: {{ user }}
    - group: {{ group }}
    - mode: 640
{% endif %} #customer_api_domain_cert

# load the first certificate from external-symphony
java_truststore_trusted_entry:
  certs_jks.manage_trusted_cert_entries:
    - name: java-truststore
    - cert_name: external-symphony
    - jks_path: /usr/java/latest/jre/lib/security/cacerts
    - jks_alias_name: external-symphony-root
    - pod_name: {{ pod_name }}
    - passphrase: "changeit"

{% endif %} # stype_list
