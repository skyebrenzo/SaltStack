# Usage:
# POD_LIST='{pod_names: ["sym-cbe2-dev-chat-glb-1"]}'
# salt-run state.orch orch.pods.init pillar="$POD_LIST"

{% set pod_names = salt['pillar.get']('pod_names', []) %}
{% if pod_names is string %}
  {% set pod_names = pod_names.split(',') %}
{% endif %}

{% for pod_name in pod_names %}
{% set client = pod_name.split('-')[0] %}
{% set target = '{client}-* and G@pod_name:{pod_name}'.format(client=client, pod_name=pod_name) %}
{% set minions = salt['saltutil.cmd'](tgt=target, tgt_type='compound', fun='test.ping').keys() %}

{% for minion in minions %}

{{minion}}_create_auth:
  salt.runner:
    - name: vault_auth.create_auth_identity_pod_instance
    - hostname: {{minion}}

{% endfor %}

{% endfor %}

# TODO: make sure jks passphrases are correct