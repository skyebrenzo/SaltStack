{% from 'common/env_vars.sls' import env,stype,pod_defaults,pod_config,hostname,domain %}
{% from 'infra/security/assets/services/tomcat/inc.sls' import truststore_pw, keystore_pw,symphony_pki_wildcard %}

{% set xpod_server = salt['grains.get']('xpod_server', False) %}

{% set xpod_keystore         = '/data/xpod/config/client.keystore' %}
{% set xpod_truststore       = '/data/xpod/config/tomcat.truststore' %}

{% set user = 'xpod' %}
{% set group = 'xpod' %}

{% if stype == 'xpod' or 'xpod' in stype %}
{% if xpod_server == True %}

# Your keystore contains 115 entries
# Alias name: symphony_prod_wildcard_full
# Entry type: trustedCertEntry
# Owner: CN=*.prod.symphony.com, EMAILADDRESS=symphony-engservices@symphony.com, OU=Engineering Services, O=Symphony Communications, L=Palo Alto, ST=California, C=US
# Issuer: EMAILADDRESS=symphony-engservices@symphony.com, CN=Symphony Intermediate Infra2 v2.0 (Prod & UAT), OU=Jedi Council, O=Symphony LLC, ST=CA, C=US
# Valid from: Fri Nov 22 04:02:37 UTC 2019 until: Mon Jul 31 04:02:37 UTC 2023
xpod_config_tomcat_truststore:
  vault_file.managed:
    - name: {{ xpod_truststore }}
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
xpod_config_tomcat_truststore_entry_root:
  certs_jks.manage_trusted_cert_entries:
    - name: "{{ xpod_truststore }}:symphony_pki_network_{{ env }}"
    - cert_name: {{ symphony_pki_wildcard }}
    - jks_path: {{ xpod_truststore }}
    - jks_alias_name: symphony_pki_network_{{ env }}
    {# - pod_name:  #}
    - passphrase: {{ truststore_pw}}
    - CN: Symphony Root CA
{% endif %}

# Your keystore contains 1 entry
# Alias name: symphony_self_signed_prod
# Entry type: PrivateKeyEntry
# Certificate chain length: 3
# Owner: CN=*.prod.symphony.com, EMAILADDRESS=symphony-engservices@symphony.com, OU=Engineering Services, O=Symphony Communications, L=Palo Alto, ST=California, C=US
# Issuer: EMAILADDRESS=symphony-engservices@symphony.com, CN=Symphony Intermediate Infra2 v2.0 (Prod & UAT), OU=Jedi Council, O=Symphony LLC, ST=CA, C=US
xpod_config_tomcat_symphony_self_signed_wildcard_keystore:
  vault_file.managed:
    - name: {{ xpod_keystore }}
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

{% endif %} # xpod_server
{% endif %} # stype

