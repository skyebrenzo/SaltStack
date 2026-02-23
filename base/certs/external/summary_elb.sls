# Usage:
# salt-call state.sls certs.external.summary_elb pillar='{pod_names: ["sym-cbe2-dev-chat-glb-1"]}'

{% set pod_names = salt['pillar.get']('pod_names', salt['cmdb.get_pod_names'](cloud_provider='aws')) %}
{% if pod_names is string %}
  {% set pod_names = pod_names.split(',') %}
{% endif %}

{% for pod_name in pod_names %}

{{pod_name}}_find_certs:
  module.run:
    - name: pod_elb.get_pod_elbs_certs_summary
    - pod_name: {{ pod_name }}

{% endfor %}
