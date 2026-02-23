
{% for file in ['elk-fe.crt','logstash-forwarder-CA.crt','logstash-forwarder.crt'] %}
elk_{{ file |replace(".", "_") }}::
  vault_file.upload:
    - vault_path: {{ salt['certs_vault.get_cert_vault_path'](file) }}
    - files:
      - vault_key: cert
        filename: /data/salt/_a_binaries/certs/elk/{{ file }}
{% endfor %}

{% for file in ['elk-fe.key','logstash-forwarder.key'] %}
elk_{{ file |replace(".", "_") }}::
  vault_file.upload:
    - vault_path: {{ salt['certs_vault.get_cert_vault_path'](file) }}
    - files:
      - vault_key: key
        filename: /data/salt/_a_binaries/certs/elk/{{ file }}
{% endfor %}
