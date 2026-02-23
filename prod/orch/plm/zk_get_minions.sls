{% set payload = salt['pillar.get']('sqs_data', {}) %}
{% set taskToken = payload.get('TaskToken', '') %}
{% set pod_name = payload.get('PodName', '') %}
{% set component_type = payload.get('ComponentType', 'null') %}
{% set saltenv = salt['config.get']('env') %}
{% set old_minions = payload.get('OldMinions', []) %}
{% set cb_profile = payload.get('profile', 'pod-scaler') %}

{% do salt.log.debug(pod_name) %}

{% if pod_name != '' %}
{% set target = salt['pillar.get']('target', 'G@stype:{component_type} and G@pod_name:{pod_name}'.format(component_type=component_type, pod_name=pod_name)) %}
{% do salt["salt_infra.get_minions"](target, timeout=30) %}
{% set all_minions = { 'all': salt["salt_infra.get_minions"](target, timeout=30), 'old': old_minions } %}
{% set minions = salt['saltutil.runner']('plm_migration_runners.get_new_active_minions', [all_minions]) %}

{% if not minions|length %}
{{pod_name}}_send_failure:
  salt.runner:
    - name: step_callback.send_failure
    - token: {{ taskToken }}
    - error: "failed finding minions for pod {{ pod_name }} "
    - profile: {{cb_profile}}
{% else %}
send_success:
  salt.runner:
    - name: step_callback.send_success
    - token: {{ taskToken }}
    - output: {{ {'Minions': minions, 'MinionsStr': minions | join(",")} | json }}
    - profile: {{cb_profile}}
{% endif %}
{% endif %}
