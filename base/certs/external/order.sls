# This orchestration finds the best certs as defined in pillar
# vault.sls vault:certificates:external-symphony:sources.
# For example, in prod environment, if a deployable cert cannot be
# found in Vault, a DigiCert is ordered. In the case of dev
# environment, if a deployable cert cannot be found in Vault, the
# disk is searched according to the paths listed in vault.sls pillar.
#
# Usage:
# salt-call state.sls certs.external.order pillar='{pod_names: ["sym-cbe2-dev-chat-glb-1"]}'

{% set pod_names = salt['pillar.get']('pod_names', []) %}
{% if pod_names is string %}
  {% set pod_names = pod_names.split(',') %}
{% endif %}

{% set test = opts['test'] %}

{% for pod_name in pod_names %}

{{pod_name}}_find_certs:
  certs.order:
    - cert_name: 'external-symphony'
    - pod_name: {{ pod_name }}
    - order: true
    - test: {{ test }}

{% endfor %}
