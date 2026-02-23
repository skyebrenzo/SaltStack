{% from 'common/env_vars.sls' import env %}

{% set osfinger = salt['grains.get']('osfinger') %}

{% if osfinger == 'CentOS Linux-7' %}

{% from 'infra/security/assets/inc.sls' import security_symphony_ca_asset_dir %}


{% if env == 'dev' or env == 'qa' %}

{% for file in ['symphony-full-chain-infra1-dev-qa.pem','symphony-full-chain-infra2-dev-qa.pem'] %}
infra_hosts_os_patches_truststore_pki_anchor_symphony_{{ file |replace(".", "_") }}::
  vault_file.managed:
    - name: /etc/pki/ca-trust/source/anchors/{{ file }}
    - vault_path: {{  salt['certs_vault.get_cert_vault_path'](file) }}
    - vault_key: cert
    - user: root
    - group: root
    - mode: 0440
    # - template: jinja
{% endfor -%}

{% endif %}

{% if env == 'prod' or env == 'uat' or env == 'stage' %}

{% for file in ['symphony-full-chain-infra1-prod-uat.pem','symphony-full-chain-infra2-prod-uat.pem'] %}
infra_hosts_os_patches_truststore_pki_anchor_symphony_{{ file |replace(".", "_") }}::
  vault_file.managed:
    - name: /etc/pki/ca-trust/source/anchors/{{ file }}
    - vault_path: {{  salt['certs_vault.get_cert_vault_path'](file) }}
    - vault_key: cert
    - user: root
    - group: root
    - mode: 0440
    # - template: jinja
{% endfor -%}

{% endif %}

{% from 'infra/security/assets/services/tomcat/inc.sls' import symphony_pki_wildcard %}

{% if symphony_pki_wildcard != "symphony_self_signed_wildcard_pem" %}
ca_trust_symphony_pki:
  certs.manage_pem_files:
    - name: "/etc/pki/ca-trust/source/anchors/symphony-pki-root.pem"
    - cert_name: {{ symphony_pki_wildcard }}
    - file_path: "/etc/pki/ca-trust/source/anchors/symphony-pki-root.pem"
    - CN: Symphony Root CA
    - keys:
      - ca_chain
    - user: root
    - group: root
    - mode: 644
{% endif %}

infra_hosts_os_patches_truststore_pki_update:
  cmd.run:
    - name: update-ca-trust


{% elif osfinger == 'Ubuntu' %}

infra_hosts_os_patches_tls_update_ca_cert:
  cmd.run:
    - name: update-ca-certificates

{% endif %}