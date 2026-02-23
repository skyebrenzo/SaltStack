# Usage:
# salt-run state.orch orch.certs.external.nondisruptive pillar='{pod_names: "sym-cbe2-dev-chat-glb-1"}'

{% set saltenv = salt['config.get']('env') %}
{% set master = salt['salt_infra.get_master']() %}
{% set pod_names = salt['pillar.get']('pod_names', []) %}
{% if pod_names is string %}
  {% set pod_names = pod_names.split(',') %}
{% endif %}
{% set test = salt['pillar.get']('test', false) %}

{% for pod_name in pod_names %}
{% set client = pod_name.split('-')[0] %}
{% set target = salt['pillar.get']('target', '{client}-* and G@pod_name:{pod_name}'.format(client=client, pod_name=pod_name)) %}
{% set minions = salt["salt_infra.get_minions"](target) %}
{% if not minions|length %}
  {% set target = salt['pillar.get']('target', 'G@pod_name:{pod_name}'.format(client=client, pod_name=pod_name)) %}
  {% set minions = salt["salt_infra.get_minions"](target) %}
{% endif %}

{% if not minions|length %}
{{pod_name}}_minions_not_found:
  test.fail_without_changes:
    - name: {{pod_name}} minions not found!
{% endif %}

{{pod_name}}_sync_all:
  salt.function:
    - name: saltutil.sync_all
    - tgt: '{{target}}'
    - tgt_type: compound
    - kwarg:
        refresh: True

{{pod_name}}_find_or_order_certs:
  salt.state:
    - sls: certs.external.order
    - tgt: '{{ master }}'
    - tgt_type: glob
    - saltenv: {{saltenv}}
    - pillar:
        pod_names:
        - {{pod_name}}
    - test: {{test}}
    - failhard: True
    - timeout: 300
    - retry:
        attempts: 3

{% for minion in minions %}
{% set minion_stype_list = salt["saltutil.cmd"](minion, "grains.get", arg=("stype",)) %}
# The returned dict should contain minion name at top level.
{% if minion in minion_stype_list %}
# Next we remove the top level, and should have a list of stypes.
{% set minion_stype_list = minion_stype_list[minion]['ret'] %}

{{minion}}_vault_auth_init:
  salt.runner:
    - name: vault_auth.create_auth_identity_pod_instance
    - arg:
        - {{minion}}
    - retry:
        attempts: 3

{{minion}}_vault_auth_token_confirm:
  salt.function:
    - name: vault_client_config.get_token
    - tgt: '{{minion}}'
    - tgt_type: glob
    - fail_function: vault_client_config.is_token

{{minion}}_state_pip_dependencies:
  salt.state:
    - sls: salt_minion.dependencies
    - tgt: '{{minion}}'
    - tgt_type: glob
    - saltenv: {{saltenv}}
    - timeout: 300
    - retry:
        attempts: 3

{% if 'tomcat' in minion_stype_list or 'hazelcast' in minion_stype_list %}
{{minion}}_state_tomcat_config_certs:
  salt.state:
    - sls: certs.external.tomcat_deploy
    - tgt: '{{minion}}'
    - tgt_type: glob
    - saltenv: {{saltenv}}
    - require:
      - salt: {{pod_name}}_find_or_order_certs
    - timeout: 300
    - retry:
        attempts: 3
{% endif %}

{% if 'nginx' in minion_stype_list %}
{{minion}}_state_nginx_config_certs:
  salt.state:
    - sls: certs.external.nginx_deploy_reload
    - tgt: '{{minion}}'
    - tgt_type: glob
    - saltenv: {{saltenv}}
    - require:
      - salt: {{pod_name}}_find_or_order_certs
    - timeout: 300
    - retry:
        attempts: 3
{% endif %}

{% else %} # minion_stype_list

{{minion}}_not_returning:
  test.fail_without_changes:
    - name: {{minion}}

{% endif%} # minion_stype_list

{% endfor %} # minions

{{pod_name}}_state_deploy_certs_to_elb:
  salt.state:
    - sls: certs.external.elb_deploy
    - tgt: '{{ master }}'
    - tgt_type: glob
    - saltenv: {{saltenv}}
    - require:
      - salt: {{pod_name}}_find_or_order_certs
    - pillar:
        pod_names:
        - {{pod_name}}
    - timeout: 300
    - retry:
        attempts: 3

{% endfor %} # pod_names
