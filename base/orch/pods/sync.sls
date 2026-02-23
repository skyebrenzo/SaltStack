# Usage:
# salt-run state.orch orch.pods.sync pillar='{pod_names: ["sym-cbe2-dev-chat-glb-1"]}'

{% set master = salt['salt_infra.get_master']() %}
{% set pod_names = salt['pillar.get']('pod_names', []) %}
{% if pod_names is string %}
  {% set pod_names = pod_names.split(',') %}
{% endif %}
{% set saltenv = salt['config.get']('env') %}

salt_run_sync_all:
  salt.runner:
    - name: saltutil.sync_all

salt_call_sync_all:
  salt.function:
    - name: saltutil.sync_all
    - tgt: '{{ master }}'
    - tgt_type: glob

{% for pod_name in pod_names %}
{% set client = pod_name.split('-')[0] %}
{% set target = '{client}-* and G@pod_name:{pod_name}'.format(client=client, pod_name=pod_name) %}

{{pod_name}}_state_dependencies:
  salt.state:
    - sls: salt_minion.dependencies
    - tgt: '{{target}}'
    - tgt_type: compound
    - saltenv: {{saltenv}}

{{pod_name}}_sync_all:
  salt.state:
    - sls: utility.state.refresh.init
    - tgt: '{{target}}'
    - tgt_type: compound
    - saltenv: {{saltenv}}

{% endfor %}
