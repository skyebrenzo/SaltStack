# Usage:
# salt-run state.orch orch.certs.external.test_vault_sockets pillar='{pod_names: "sym-sre1-dev-chat-glb-1,sym-sre2-dev-chat-glb-1"}'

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

{% for minion in minions %}
{% set minion_stype_list = salt["saltutil.cmd"](minion, "grains.get", arg=("stype",)) %}
# The returned dict should contain minion name at top level.
{% if minion in minion_stype_list %}
# Next we remove the top level, and should have a list of stypes.
{% set minion_stype_list = minion_stype_list[minion]['ret'] %}

{% if "tomcat" in minion_stype_list %}

{{minion}}_state_test_vault_sockets:
  salt.state:
    - sls: certs.external.test_vault_sockets
    - tgt: '{{minion}}'
    - tgt_type: glob
    - saltenv: {{saltenv}}
    - timeout: 300
    - retry:
        attempts: 0

{% endif %}

{% else %} # minion_stype_list

{{minion}}_not_returning:
  test.fail_without_changes:
    - name: {{minion}}

{% endif%} # minion_stype_list

{% endfor %} # minions

{% endfor %} # pod_names
