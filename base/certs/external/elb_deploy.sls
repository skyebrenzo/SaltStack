# ---------------------------------------------------------------------------
# This orchestration deploys certificates from Vault to external elb
#
# Usage:
# POD_LIST='{pod_names: ["sym-sre250-dev-chat-glb-1"]}'
# salt-call state.sls certs.external.elb_deploy pillar="$POD_LIST"
# ----------------------------------------------------------------------------

{% set pod_names = salt['pillar.get']('pod_names', []) %}
{% if pod_names is string %}
  {% set pod_names = pod_names.split(',') %}
{% endif %}

{% set env = salt['config.get']('env', 'dev') %}

{% for pod_name in pod_names %}

{% set pod_pillar_sls = '/srv/pillar/'+env+'/pods/'+pod_name+'.sls' %}
{% set enable_customer_domain_cert = salt['file.grep'](pod_pillar_sls, 'enable_customer_domain_cert:\s*\K[\w-]+', '-oP')['stdout'].lower() %}
{% set enable_customer_api_domain_cert = salt['file.grep'](pod_pillar_sls, 'enable_customer_api_domain_cert:\s*\K[\w-]+', '-oP')['stdout'].lower() %}
{% if enable_customer_domain_cert == "true" %}
  {% set external_elb_cert_name = salt['file.grep'](pod_pillar_sls, 'customer_domain_cert_name:\s*\K[\w-]+', '-oP')['stdout'] %}
{% elif enable_customer_domain_cert == "false" %}
  {% set external_elb_cert_name = 'external-symphony' %}
{% else %}
  {% if enable_customer_api_domain_cert == "true" %}
    {% set external_elb_cert_name = 'customer-api-domain-cert' %}
  {% else %}
    {% set external_elb_cert_name = 'external-symphony' %}
  {% endif %} # end enable_customer_api_domain_cert
{% endif %} # end enable_customer_domain_cert

{% set internal_elb_cert_name = 'external-symphony' %}

# Deploying cert to loadbalancer
{{pod_name}}_pod_elb_external_cert_vars:
  test.nop:
    - name: {{ external_elb_cert_name }}

{{pod_name}}_pod_elb_external_cert_deploy:
  module.run:
    - name: pod_elb.deploy_pod_cert
    - cert_name: {{ external_elb_cert_name }}
    - pod_name: {{ pod_name }}
    - scheme: external

{{pod_name}}_pod_elb_internal_cert_vars:
  test.nop:
    - name: {{ internal_elb_cert_name }}

{{pod_name}}_pod_elb_internal_cert_deploy:
  module.run:
    - name: pod_elb.deploy_pod_cert
    - cert_name: {{ internal_elb_cert_name }}
    - pod_name: {{ pod_name }}
    - scheme: internal

{% endfor %} # pod_names
