
tomcat_config_tomcat_support_portal_cert:
  vault_file.upload:
    - vault_path: {{ salt['certs_vault.get_cert_vault_path']('support_portal') }}
    - files:
      - vault_key: cert
        filename: /data/salt/_a_binaries/certs/tomcat/support-portal.cert

tomcat_config_tomcat_truststore:
  vault_file.upload:
    - vault_path: {{ salt['certs_vault.get_cert_vault_path']('tomcat') }}
    - files:
      - vault_key: jks_truststore_b64
        filename: /data/salt/_a_binaries/certs/tomcat/tomcat.truststore
        encoding: base64

tomcat_config_tomcat_blank_keystore:
  vault_file.upload:
    - vault_path: {{ salt['certs_vault.get_cert_vault_path']('blank') }}
    - files:
      - vault_key: jks_keystore_b64
        filename: /data/salt/_a_binaries/certs/tomcat/blank.keystore
        encoding: base64

tomcat_config_tomcat_symphony_self_signed_wildcard_keystore:
  vault_file.upload:
    - vault_path: {{ salt['certs_vault.get_cert_vault_path']('symphony_self_signed_wildcard') }}
    - files:
      - vault_key: jks_keystore_b64
        filename: /data/salt/_a_binaries/certs/tomcat/symphony_self_signed_wildcard.jks
        encoding: base64
