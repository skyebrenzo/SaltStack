# Usage:
# MINION=sym-cbe2-dev-chat-glb-1-ause1-all
# salt $MINION state.sls certs.test_external_sockets saltenv=dev

{% from 'common/env_vars.sls' import pod_name,pod_config,stype_list,env %}

{% set customer_api_domain_cert = salt['pillar.get'](pod_config + ':enable_customer_api_domain_cert', False) %}
{% set tomcat_internal_cert = salt['pillar.get']('vault:certificates:internal-backend:parameters:name', 'sym_infra_{{env}}_wildcard4') %}

{% if 'tomcat' in stype_list %}
tomcat_8443:
  certs_test.vault_socket:
    - name: 'tomcat_8443'
    - cert_name: {{ tomcat_internal_cert }}
    - hostname: localhost
    - port: 8443

tomcat_8444:
  certs_test.vault_socket:
    - name: 'tomcat_8444'
{% if customer_api_domain_cert %}
    - cert_name: customer-api-domain-cert
{% else %}
    - cert_name: external-symphony
{% endif %} # customer_api_domain_cert
    - pod_name: {{ pod_name }}
    - hostname: localhost
    - port: 8444
{% endif %} # stype_list

{% if 'nginx' in stype_list %}
nginx_443:
  certs_test.vault_socket:
    - name: 'nginx_443'
    - cert_name: external-symphony
    - pod_name: {{ pod_name }}
    - hostname: localhost
    - port: 443
{% endif %} # stype_list
