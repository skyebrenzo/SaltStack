{% from 'infra/security/assets/inc.sls' import security_apps_dir %}
{% from 'infra/security/assets/services/tomcat/inc.sls' import truststore_pw, keystore_pw, symphony_pki_wildcard, symphony_pki_wildcard %}
{% from 'hadoop/inc.sls' import hadoop_user,hadoop_group %}
{% from 'common/env_vars.sls' import stype_list,env %}

{% if 'hslave' in stype_list %}

hadoop_install_certs:
  vault_file.managed:
    - name: /data/hadoop/certs/keystore
    - vault_path: {{ salt['certs_vault.get_cert_vault_path'](symphony_pki_wildcard) }}
    - vault_key:
        cert: cert
        ca_chain: ca_chain
        private_key: key
    - output: jks
    - jks_name: symphony_self_signed_{{ env }}
    - jks_passphrase: {{ keystore_pw }}
    - user: {{ hadoop_user }}
    - group: {{ hadoop_group }}
    - mode: 640

hadoop_install_truststore:
  vault_file.managed:
    - name: /data/hadoop/certs/symphony_truststore
    - vault_path: {{ salt['certs_vault.get_cert_vault_path']('tomcat') }}
    - vault_key: jks_truststore_b64
    - encoding: base64
    - user: {{ hadoop_user }}
    - group: {{ hadoop_group }}
    - dir_mode: 750
    - mode: 640
{% if symphony_pki_wildcard != "symphony_self_signed_wildcard_pem" %}
    - replace: false
{% endif %}


{% if symphony_pki_wildcard != "symphony_self_signed_wildcard_pem" %}
hadoop_truststore_entry_network:
  certs_jks.manage_trusted_cert_entries:
    - name: "/data/hadoop/certs/symphony_truststore:symphony_pki_network_{{ env }}"
    - cert_name: {{ symphony_pki_wildcard }}
    - jks_path: /data/hadoop/certs/symphony_truststore
    - jks_alias_name: symphony_pki_network_{{ env }}
    {# - pod_name:  #}
    - passphrase: {{ truststore_pw}}
    - CN: Symphony Root CA
{% endif %}

{% endif %} # stype_list
