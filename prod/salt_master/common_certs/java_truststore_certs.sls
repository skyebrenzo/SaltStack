{% from 'common/env_vars.sls' import env %}
{% from 'infra/security/assets/inc.sls' import security_symphony_ca_asset_dir %}

java_truststore_symphony_ca_dev_cert:
  vault_file.upload:
    - vault_path: {{  salt['certs_vault.get_cert_vault_path']('ES_Root_CA_Dev.crt') }}
    - files:
      - vault_key: cert
        filename: /data/salt/_a_binaries/certs/assets-public/symphony_ca/symphony_ca_dev_qa-public-20171120_v0/ES_Root_CA_Dev.crt

{% if env == 'dev' or env == 'qa' %}
{% for file in ['symphony-intermediate-infra1-dev-qa.pem','symphony-intermediate-infra2-dev-qa.pem']  %}

java_truststore_{{ file |replace(".", "_") }}_cert::
  vault_file.upload:
    - vault_path: {{  salt['certs_vault.get_cert_vault_path'](file) }}
    - files:
      - vault_key: cert
        filename: /data/salt/_a_binaries/certs/{{ security_symphony_ca_asset_dir }}/{{ file }}
  
{% endfor %}
{% endif %}


{% if env == 'prod' or env == 'uat' or env == 'stage' %}

java_truststore_symphony_ca_prod_cert:
  vault_file.upload:
    - vault_path: {{  salt['certs_vault.get_cert_vault_path']('ES_Root_CA_Prod.crt') }}
    - files:
      - vault_key: cert
        filename: /data/salt/_a_binaries/certs/assets-public/symphony_ca/symphony_ca_dev_qa-public-20171120_v0/ES_Root_CA_Prod.crt

{% for file in ['symphony-intermediate-infra1-prod-uat.pem','symphony-intermediate-infra2-prod-uat.pem'] %}
java_truststore_{{ file |replace(".", "_") }}_cert::
  vault_file.upload:
    - vault_path: {{  salt['certs_vault.get_cert_vault_path'](file) }}
    - files:
      - vault_key: cert
        filename: /data/salt/_a_binaries/certs/{{ security_symphony_ca_asset_dir }}/{{ file }}

{% endfor %}
{% endif %}
