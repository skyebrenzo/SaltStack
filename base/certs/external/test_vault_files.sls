# Usage:
# salt $MINION state.sls certs.external.summary_files saltenv=$SALTENV

{% from 'common/env_vars.sls' import env,pod_name,pod_config,stype_list %}
{% from 'nginx/inc.sls' import certs_dir %}
{% set minion = salt['grains.get']('id') %}

{% set customer_api_domain_cert = salt['pillar.get'](pod_config + ':enable_customer_api_domain_cert', False) %}
{% set app_install_dir = '/data/tomcat' %}

{% from 'infra/security/assets/services/tomcat/inc.sls' import truststore_pw, keystore_pw, symphony_pki_wildcard %}
{% set pod_domain_specific_keystore_password = salt['pillar.get'](pod_config+':pod_domain_specific_keystore_password', '') %}
{% set api_keystore_password = salt['pillar.get'](pod_config + ':api_keystore_password', pod_domain_specific_keystore_password) %}
{% from 'common/env_vars.sls' import pod_defaults %}
{% set blank_keystore_pw = salt['pillar.get'](pod_defaults + ':blank_keystore_password') %} 

{# {{minion}}_nginx:
  module.run:
    - name: certs_utils.load_pem_files_to_cert_chain_summary
    - filenames:
      - {{ certs_dir }}/{{ pod_name }}-public-chain.pem
      - {{ certs_dir }}/{{ pod_name }}-private.pem #}

{# {{minion}}_pod_domain_specific_keystore:
  module.run:
    - name: certs_jks.jks_path_to_named_cert_chain_summary
    - jks_path: {{ app_install_dir }}/certs/{{pod_name}}.jks
    - passphrase: {{ pod_domain_specific_keystore_password }} #}

{# {% if customer_api_domain_cert %}
{{minion}}_api_keystore:
  module.run:
    - name: certs_jks.jks_path_to_named_cert_chain_summary
    - jks_path: {{ app_install_dir }}/certs/api.keystore
    - passphrase: {{ api_keystore_password }}
{% endif %} #}

{{minion}}_self_signed_wildcard_vault_jks:
  certs_test.vault_jks:
    - cert_name: {{ symphony_pki_wildcard }}
    - jks_alias: sym_dev_wildcard
    - jks_path: {{ app_install_dir }}/certs/symphony_self_signed_wildcard.jks
    - jks_passphrase: {{ keystore_pw }}

{# {{minion}}_blank_keystore:
  module.run:
    - name: certs_jks.jks_path_to_named_cert_chain_summary
    - jks_path: {{ app_install_dir }}/certs/blank.keystore
    - passphrase: {{ blank_keystore_pw }} #}

{# {{minion}}_support_portal_cert:
  module.run:
    - name: certs_utils.load_pem_files_to_cert_chain_summary
    - filenames:
      - {{ app_install_dir }}/certs/support-portal.cert #}

{# {{minion}}_tomcat_truststore:
  module.run:
    - name: certs_jks.jks_path_to_truststore_summary
    - jks_path: {{ app_install_dir }}/certs/tomcat.truststore #}

{# {{minion}}_mongo_certs_db:
  module.run:
    - name: certs_utils.load_pem_files_to_cert_chain_summary
    - filenames:
      - /data/mongo/certs/mongodb.pem
      - /data/mongo/certs/mongoCA.pem #}

{{minion}}_solr_vault_jks:
  certs_test.vault_jks:
    - cert_name: {{ symphony_pki_wildcard }}
    - jks_alias: sym_dev_wildcard
    - jks_path: /data/solr/certs/keystore
    - jks_passphrase: {{ keystore_pw }}

{# {{minion}}_solr_truststore:
  module.run:
    - name: certs_jks.jks_path_to_truststore_summary
    - jks_path: /data/solr/certs/symphony_truststore #}

{{minion}}_hadoop_vault_jks:
  certs_test.vault_jks:
    - cert_name: {{ symphony_pki_wildcard }}
    - jks_alias: sym_dev_wildcard
    - jks_path: /data/hadoop/certs/keystore
    - jks_passphrase: {{ keystore_pw }}

{# {{minion}}_hadoop_truststore:
  module.run:
    - name: certs_jks.jks_path_to_truststore_summary
    - jks_path: /data/hadoop/certs/symphony_truststore #}

{{minion}}_hbase_vault_jks:
  certs_test.vault_jks:
    - cert_name: {{ symphony_pki_wildcard }}
    - jks_alias: sym_dev_wildcard
    - jks_path: /data/hbase/certs/keystore
    - jks_passphrase: {{ keystore_pw }}

{# {{minion}}_hbase_truststore:
  module.run:
    - name: certs_jks.jks_path_to_truststore_summary
    - jks_path: /data/hbase/certs/symphony_truststore #}
