# Usage:
# POD_LIST='{pod_names: ["sym-cbe2-dev-chat-glb-1"]}'
# salt-run state.orch orch.pods.tomcat_config_restart pillar="$POD_LIST"

{% set pod_names = salt['pillar.get']('pod_names', []) %}
{% if pod_names is string %}
  {% set pod_names = pod_names.split(',') %}
{% endif %}

{% for pod_name in pod_names %}
{% set client = pod_name.split('-')[0] %}
{% set target = '{client}-* and G@pod_name:{pod_name}'.format(client=client, pod_name=pod_name) %}
{% set saltenv = salt['config.get']('env') %}

{{pod_name}}_tomcat_config:
  salt.state:
    - sls: tomcat.config
    - tgt: '{{target}} and G@stype:tomcat'
    - tgt_type: compound
    - saltenv: {{saltenv}}

{{pod_name}}_tomcat_restart:
  salt.function:
    - name: cmd.run
    - tgt: '{{target}} and G@stype:tomcat'
    - tgt_type: compound
    - arg:
      - service tomcat restart

{% endfor %}
