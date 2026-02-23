# Usage:
# salt-call state.sls certs.external.summary pillar='{pod_names: ["sym-cbe2-dev-chat-glb-1"]}'

{% set pod_names = salt['pillar.get']('pod_names', salt['cmdb.get_pod_names']()) %}
{% if pod_names is string %}
  {% set pod_names = pod_names.split(',') %}
{% endif %}

{% set env = salt['config.get']('env', 'dev') %}

{% for pod_name in pod_names %}

{% set pod_pillar_sls = '/srv/pillar/'+env+'/pods/'+pod_name+'.sls' %}
{% set enable_customer_domain_cert = salt['file.grep'](pod_pillar_sls, 'enable_customer_domain_cert:\s*\K[\w-]+', '-oP')['stdout'].lower() %}
{% set enable_customer_api_domain_cert = salt['file.grep'](pod_pillar_sls, 'enable_customer_api_domain_cert:\s*\K[\w-]+', '-oP')['stdout'].lower() %}
{% if enable_customer_domain_cert == "true" %}
  {% set customer_domain_cert_name = salt['file.grep'](pod_pillar_sls, 'customer_domain_cert_name:\s*\K[\w-]+', '-oP')['stdout'] %}
{% elif enable_customer_domain_cert == "false" %}
  {% set customer_domain_cert_name = 'external-symphony' %}
{% else %} # default to legacy behavior
  {% if enable_customer_api_domain_cert == "true" %}
    {% set customer_domain_cert_name = 'customer-api-domain-cert' %}
  {% else %}
    {% set customer_domain_cert_name = 'external-symphony' %}
  {% endif %} # end enable_customer_api_domain_cert
{% endif %} # end enable_customer_domain_cert

{% if enable_customer_api_domain_cert == "true" %}
  {% set customer_api_domain_cert_name = 'customer-api-domain-cert' %}
{% else %}
  {% set customer_api_domain_cert_name = 'external-symphony' %}
{% endif %} # end enable_customer_api_domain_cert


{% set internal_elb_cert_name = 'external-symphony' %}

{{pod_name}}_vault_external-symphony:
  module.run:
    - name: certs.get_certs_summary
    - cert_name: 'external-symphony'
    - pod_name: {{ pod_name }}

{% if enable_customer_domain_cert == "true" %}
{{pod_name}}_vault_customer-domain-cert:
  module.run:
    - name: certs.get_certs_summary
    - cert_name: {{ customer_domain_cert_name }}
    - pod_name: {{ pod_name }}
{% endif %}

{% if enable_customer_api_domain_cert == "true" %}
{{pod_name}}_vault_customer-api-domain-cert:
  module.run:
    - name: certs.get_certs_summary
    - cert_name: {{ customer_api_domain_cert_name }}
    - pod_name: {{ pod_name }}
{% endif %}

{% endfor %}
