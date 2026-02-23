{% from 'common/env_vars.sls'           import env,pod_defaults,pod_config %}
{% from 'infra/security/assets/inc.sls' import security_symphony_ca_asset_dir %}
{% from 'infra/security/assets/services/tomcat/inc.sls' import symphony_pki_wildcard %}

{% if env == 'dev' or env == 'qa' %}
{% set files = ['symphony-intermediate-infra1-dev-qa.pem','symphony-intermediate-infra2-dev-qa.pem','symphony-ca-dev-qa.pem'] %}
{% elif env == 'prod' or env == 'uat' or env == 'stage' %}
{% set files = ['symphony-intermediate-infra1-prod-uat.pem','symphony-intermediate-infra2-prod-uat.pem','symphony-ca-prod-uat.pem'] %}
{% endif %}

{% for file in files %}
infra_os_patches_truststore_python_certifi_{{ file |replace(".", "_") }}::
  certs.add_pem_to_certifi:
    - name: file
    - cert_name: {{ file }}
{% endfor %}

ca_certifi_digicert_global_root_g2:
  certs.add_pem_to_certifi:
    - name: "ca_certifi_digicert_global_root_g2"
    - cert_name: digicert_global_root_g2

ca_certifi_symphony_pki:
  certs.add_pem_to_certifi:
    - name: "ca_certifi_symphony_pki"
    - cert_name: {{ symphony_pki_wildcard }}
