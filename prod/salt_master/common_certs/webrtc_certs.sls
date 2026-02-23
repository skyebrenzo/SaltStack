
webrtc_keystore:
  vault_file.upload:
    - vault_path: {{ salt['certs_vault.get_cert_vault_path']('webrtc.keystore') }}
    - files:
      - vault_key: jks_keystore_b64
        filename: /data/salt/_a_binaries/certs/webrtc/webrtc.keystore
        encoding: base64
