{% set payload = salt['pillar.get']('sqs_data', {}) %}
{% set taskToken = payload.get('TaskToken', '') %}
{% set pod_name = payload.get('PodName', '') %}
{% set component_type = payload.get('ComponentType', 'null') %}
{% set saltenv = salt['config.get']('env') %}
{% set old_minions = payload.get('OldMinions', []) %}
{% set cb_profile = payload.get('profile', 'pod-scaler') %}

{% do salt.log.debug(pod_name) %}

{% if not old_minions|length %}
{{pod_name}}_send_failure:
  salt.runner:
    - name: step_callback.send_failure
    - token: {{ taskToken }}
    - error: "failed finding minions for pod {{ pod_name }} "
    - profile: {{cb_profile}}
{% else %}

{% for minions in old_minions %}
{% set leader = salt['cmd.shell']('echo srvr | nc {minions} 2181 | grep Mode | cut -d: -f 2|xargs'.format(minions=minions)) %}

{% if leader|string == 'leader' %}
{{minions}}_send_success:
  salt.runner:
    - name: step_callback.send_success
    - token: {{ taskToken }}
    - output: {{ {'Zleader': minions} | json }}
    - profile: {{cb_profile}}
{% endif %}
{% endfor %}

{% endif %}