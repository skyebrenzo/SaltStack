{% from 'common/env_vars.sls' import env %}
{% from 'infra/security/assets/inc.sls' import security_symphony_ca_asset_dir %}


{% if env == 'dev' or env == 'qa' %}

{% for file in ['symphony-intermediate-infra1-dev-qa.pem','symphony-intermediate-infra2-dev-qa.pem','symphony-ca-dev-qa.pem'] %}

infra_os_patches_truststore_python_certifi_{{ file |replace(".", "_") }}::
  vault_file.upload:
    - vault_path: {{  salt['certs_vault.get_cert_vault_path'](file) }}
    - files:
      - vault_key: cert
        filename: /data/salt/_a_binaries/certs/{{ security_symphony_ca_asset_dir }}/{{ file }}

{% endfor %}

{% endif %}

{% if env == 'prod' or env == 'uat' or env == 'stage' %}

{% for file in ['symphony-intermediate-infra1-dev-qa.pem','symphony-intermediate-infra2-dev-qa.pem','symphony-ca-dev-qa.pem'] %}
infra_os_patches_truststore_python_certifi_{{ file |replace(".", "_") }}::
  vault_file.upload:
    - vault_path: {{  salt['certs_vault.get_cert_vault_path'](file) }}
    - files:
      - vault_key: cert
        filename: /data/salt/_a_binaries/certs/{{ security_symphony_ca_asset_dir }}/{{ file }}

{% endfor %}

{% endif %}