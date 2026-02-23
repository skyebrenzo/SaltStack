
mongo_config_mongo_ca:
  vault_file.upload:
    - vault_path: {{ salt['certs_vault.get_cert_vault_path']('mongoCA.pem') }}
    - files:
      - vault_key: cert
        filename: /data/salt/_a_binaries/certs/mongo/mongoCA.pem

mongo_config_mongo_db:
  vault_file.upload:
    - vault_path: {{ salt['certs_vault.get_cert_vault_path']('mongodb.pem') }}
    - files:
      - vault_key: cert
        filename: /data/salt/_a_binaries/certs/mongo/mongodb.pem
