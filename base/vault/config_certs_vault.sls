vault_tls_cert:
  file.managed:
    - name: /etc/vault/tls/ca.pem
    - source: salt://_a_binaries/certs/symphony_pki_root.pem
    - user: root
    - group: root
    - mode: 644