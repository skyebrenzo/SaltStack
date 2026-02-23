# Usage:
# MINION=sym-cbe2-dev-chat-glb-1-ause1-all
# SALTENV=dev
# salt $MINION state.sls certs.external.summary_sockets saltenv=$SALTENV

{% from 'common/env_vars.sls' import pod_name,pod_config,stype_list,env %}

{% set customer_api_domain_cert = salt['pillar.get'](pod_config + ':enable_customer_api_domain_cert', False) %}
{% set tomcat_internal_cert = salt['pillar.get']('vault:certificates:internal-backend:parameters:name', 'sym_infra_{{env}}_wildcard4') %}

{% if 'tomcat' in stype_list %}
tomcat_8443:
  module.run:
    - name: certs_socket.get_cert_chain_summary
    - cert_name: {{ tomcat_internal_cert }}
    - hostname: localhost
    - port: 8443

tomcat_8444:
  module.run:
    - name: certs_socket.get_cert_chain_summary
{% if customer_api_domain_cert %}
    - cert_name: customer-api-domain-cert
{% else %}
    - cert_name: external-symphony
{% endif %} # customer_api_domain_cert
    - hostname: localhost
    - port: 8444
{% endif %} # stype_list

{% if 'nginx' in stype_list %}
nginx_443:
  module.run:
    - name: certs_socket.get_cert_chain_summary
    - cert_name: external-symphony
    - hostname: localhost
    - port: 443
{% endif %} # stype_list
