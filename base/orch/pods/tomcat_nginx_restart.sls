# Usage:
# POD_LIST='{pod_names: ["sym-cbe2-dev-chat-glb-1"]}'
# salt-run state.orch orch.pods.restart_tomcat_nginx pillar="$POD_LIST"

{% set pod_names = salt['pillar.get']('pod_names', []) %}
{% if pod_names is string %}
  {% set pod_names = pod_names.split(',') %}
{% endif %}

{% for pod_name in pod_names %}
{% set client = pod_name.split('-')[0] %}
{% set target = '{client}-* and G@pod_name:{pod_name}'.format(client=client, pod_name=pod_name) %}

{{pod_name}}_restart_tomcat:
  salt.function:
    - name: cmd.run
    - tgt: '{{target}} and G@stype:tomcat'
    - tgt_type: compound
    - arg:
      - service tomcat restart

{{pod_name}}_reload_nginx:
  salt.function:
    - name: cmd.run
    - tgt: '{{target}} and G@stype:nginx'
    - tgt_type: compound
    - arg:
      - service nginx reload

{% endfor %}
