{% from 'common/env_vars.sls' import env %}
{% from 'infra/security/assets/inc.sls' import security_symphony_ca_asset_dir %}

{% set osfinger = salt['grains.get']('osfinger') %}

{% if osfinger == 'CentOS Linux-7' %}

{% if env == 'dev' or env == 'qa' %}
consul_tls_truststore_symphony_ca_dev_qa:
  file.managed:
    - name: /etc/pki/ca-trust/source/anchors/symphony-ca-dev-qa.pem
    - source: salt://_a_binaries/certs/{{ security_symphony_ca_asset_dir }}/symphony-ca-dev-qa.pem
    - user: root
    - group: root

consul_tls_truststore_symphony_infra1_dev_qa:
  file.managed:
    - name: /etc/pki/ca-trust/source/anchors/symphony-intermediate-infra1-dev-qa.pem
    - source: salt://_a_binaries/certs/{{ security_symphony_ca_asset_dir }}/symphony-intermediate-infra1-dev-qa.pem
    - user: root
    - group: root

consul_tls_truststore_symphony_infra2_dev_qa:
  file.managed:
    - name: /etc/pki/ca-trust/source/anchors/symphony-intermediate-infra2-dev-qa.pem
    - source: salt://_a_binaries/certs/{{ security_symphony_ca_asset_dir }}/symphony-intermediate-infra2-dev-qa.pem
    - user: root
    - group: root

{% elif env == 'uat' or env == 'stage' or env == 'prod' %}
consul_tls_truststore_symphony_ca_prod_uat:
  file.managed:
    - name: /etc/pki/ca-trust/source/anchors/symphony-ca-prod-uat.pem
    - source: salt://_a_binaries/certs/{{ security_symphony_ca_asset_dir }}/symphony-ca-prod-uat.pem
    - user: root
    - group: root

consul_tls_truststore_symphony_infra1_prod_uat:
  file.managed:
    - name: /etc/pki/ca-trust/source/anchors/symphony-intermediate-infra1-prod-uat.pem
    - source: salt://_a_binaries/certs/{{ security_symphony_ca_asset_dir }}/symphony-intermediate-infra1-prod-uat.pem
    - user: root
    - group: root

consul_tls_truststore_symphony_infra2_prod_uat:
  file.managed:
    - name: /etc/pki/ca-trust/source/anchors/symphony-intermediate-infra2-prod-uat.pem
    - source: salt://_a_binaries/certs/{{ security_symphony_ca_asset_dir }}/symphony-intermediate-infra2-prod-uat.pem
    - user: root
    - group: root

{% endif %}

consul_tls_truststore_update:
  cmd.run:
    - name: update-ca-trust

{% endif %}
