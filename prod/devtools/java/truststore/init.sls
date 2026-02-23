{% from 'common/env_vars.sls'           import java, env, pod_defaults, pod_config %}
{% from 'infra/security/assets/inc.sls' import security_symphony_ca_asset_dir %}

{% if java == 'openjdk8' %}
{% set keytool_bin = '/usr/lib/jvm/java-openjdk/jre/bin/keytool' %}
{% set cacerts_path = '/usr/lib/jvm/java-openjdk/jre/lib/security/cacerts' %}
{% else %}
{% set keytool_bin = '/usr/java/default/bin/keytool' %}
{% set cacerts_path = '/usr/java/default/jre/lib/security/cacerts' %}
{% endif %}

devtools_java_truststore_dir_create:
  file.directory:
    - name: /data/certs
    - mode: 750


# devtools_java_truststore_godaddy_intermediate_cert_clear:
#  cmd.run:
#    - name: {{ keytool_bin }} -delete -alias godaddy_gdig2 -keystore {{ cacerts_path }} -storepass changeit -noprompt; echo



{% if env == 'dev' or env =='qa' %}

# ==========================================================
# Add the Symphony CA v0 on dev and qa environments
# ==========================================================
{% set user  = 'centos' %}
{% set group = 'devops' %}

devtools_java_truststore_symphony_ca_dev_cert_create:
  group.present:
    - name: {{ group }}
  vault_file.managed:
    - name: /data/certs/ES_Root_CA_Dev.crt
    - vault_path: {{  salt['certs_vault.get_cert_vault_path']('ES_Root_CA_Dev.crt') }}
    - vault_key: cert
    - user: {{ user }}
    - group: {{ group }}
    - mode: 660

devtools_java_truststore_symphony_ca_dev_cert_delete:
  cmd.run:
    - name: {{ keytool_bin }} -delete -alias symphony_ca_dev -keystore {{ cacerts_path }} -storepass changeit -noprompt; echo

devtools_java_truststore_symphony_ca_dev_cert_install:
  cmd.run:
    - name:  {{ keytool_bin }} -importcert -file /data/certs/ES_Root_CA_Dev.crt  -alias symphony_ca_dev -keystore {{ cacerts_path }} -storepass changeit -trustcacerts -noprompt
    - unless: {{ keytool_bin }} -list -alias symphony_ca_dev -keystore {{ cacerts_path }} -storepass changeit

# =============================================================
# Add the Symphony CA v2 (Dev & QA) on dev and qa environments
# =============================================================
{% for file in ['symphony-intermediate-infra1-dev-qa.pem','symphony-intermediate-infra2-dev-qa.pem'] %}
devtools_java_truststore_{{ file |replace(".", "_") }}_copy::
  group.present:
    - name: {{ group }}
  vault_file.managed:
    - name: /data/certs/{{ file }}
    - vault_path: {{ salt['certs_vault.get_cert_vault_path'](file) }}
    - vault_key: cert
    - user: {{ user }}
    - group: {{ group }}
    - mode: 660

devtools_java_truststore_{{ file |replace(".", "_") }}_delete:
  cmd.run:
    - name: {{ keytool_bin }} -delete -alias {{ file |replace(".", "_")|replace("-", "_") }} -keystore {{ cacerts_path }} -storepass changeit -noprompt; echo

devtools_java_truststore_{{ file |replace(".", "_") }}_install:
  cmd.run:
    - name:  {{ keytool_bin }} -importcert -file /data/certs/{{ file }}  -alias {{ file |replace(".", "_")|replace("-", "_") }} -keystore {{ cacerts_path }} -storepass changeit -trustcacerts -noprompt
    - unless: {{ keytool_bin }} -list -alias {{ file |replace(".", "_")|replace("-", "_") }} -keystore {{ cacerts_path }} -storepass changeit
{% endfor %}
{% endif %}


{% if env == 'stage' or env =='uat' or env == 'prod' %}
# ==========================================================
# Add the Symphony CA v0 on stage/uat/prod
# ==========================================================
{% set user  = 'centos' %}
{% set group = 'devops' %}

devtools_java_truststore_symphony_ca_prod_uat_cert_create:
  group.present:
    - name: {{ group }}
  vault_file.managed:
    - name: /data/certs/ES_Root_CA_Prod.crt
    - vault_path: {{  salt['certs_vault.get_cert_vault_path']('ES_Root_CA_Prod.crt') }}
    - vault_key: cert
    - user: {{ user }}
    - group: {{ group }}
    - mode: 660

devtools_java_truststore_symphony_ca_prod_uat_cert_delete:
  cmd.run:
    - name: {{ keytool_bin }} -delete -alias symphony_ca_prod_uat -keystore {{ cacerts_path }} -storepass changeit -noprompt; echo

devtools_java_truststore_symphony_ca_prod_uat_cert_install:
  cmd.run:
    - name:  {{ keytool_bin }} -importcert -file /data/certs/ES_Root_CA_Prod.crt  -alias symphony_ca_prod_uat -keystore {{ cacerts_path }} -storepass changeit -trustcacerts -noprompt
    - unless: {{ keytool_bin }} -list -alias symphony_ca_prod_uat -keystore {{ cacerts_path }} -storepass changeit

# =============================================================
# Add the Symphony CA v2 (UAT & PROD) on stage/uat/prod
# =============================================================
{% for file in ['symphony-intermediate-infra1-prod-uat.pem','symphony-intermediate-infra2-prod-uat.pem'] %}
devtools_java_truststore2_{{ file |replace(".", "_") }}_copy::
  group.present:
    - name: {{ group }}
  vault_file.managed:
    - name: /data/certs/{{ file }}
    - vault_path: {{ salt['certs_vault.get_cert_vault_path'](file) }}
    - vault_key: cert
    - user: {{ user }}
    - group: {{ group }}
    - mode: 660

devtools_java_truststore2_{{ file |replace(".", "_") }}_delete:
  cmd.run:
    - name: {{ keytool_bin }} -delete -alias {{ file |replace(".", "_")|replace("-", "_") }} -keystore {{ cacerts_path }} -storepass changeit -noprompt; echo

devtools_java_truststore2_{{ file |replace(".", "_") }}_install:
  cmd.run:
    - name:  {{ keytool_bin }} -importcert -file /data/certs/{{ file }}  -alias {{ file |replace(".", "_")|replace("-", "_") }} -keystore {{ cacerts_path }} -storepass changeit -trustcacerts -noprompt
    - unless: {{ keytool_bin }} -list -alias {{ file |replace(".", "_")|replace("-", "_") }} -keystore {{ cacerts_path }} -storepass changeit
{% endfor %}
{% endif %}

