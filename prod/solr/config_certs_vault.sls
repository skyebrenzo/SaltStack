{% from 'infra/security/assets/inc.sls' import security_apps_dir %}
{% from 'infra/security/assets/services/tomcat/inc.sls' import truststore_pw, keystore_pw, symphony_pki_wildcard %}
{% from 'common/env_vars.sls' import stype_list,env %}


{% set user = pillar['solr']['user'] %}
{% set group = pillar['solr']['group'] %}

{% if 'solr' in stype_list %}

solr_install_tomcat_keystore:
  vault_file.managed:
    - name: /data/solr/certs/keystore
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

solr_install_tomcat_truststore:
  vault_file.managed:
    - name: /data/solr/certs/symphony_truststore
    - vault_path: {{ salt['certs_vault.get_cert_vault_path']('tomcat') }}
    - vault_key: jks_truststore_b64
    - encoding: base64
    - user: {{ user }}
    - group: {{ group }}
    - mode: 644
{% if symphony_pki_wildcard != "symphony_self_signed_wildcard_pem" %}
    - replace: false
{% endif %}


{% if symphony_pki_wildcard != "symphony_self_signed_wildcard_pem" %}
solr_truststore_entry_network:
  certs_jks.manage_trusted_cert_entries:
    - name: "/data/solr/certs/symphony_truststore:symphony_pki_network_{{ env }}"
    - cert_name: {{ symphony_pki_wildcard }}
    - jks_path: /data/solr/certs/symphony_truststore
    - jks_alias_name: symphony_pki_network_{{ env }}
    {# - pod_name:  #}
    - passphrase: {{ truststore_pw}}
    - CN: Symphony Root CA
{% endif %}

{% endif %} # stype_list
