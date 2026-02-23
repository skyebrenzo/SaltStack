{% set payload = salt['pillar.get']('sqs_data', {}) %}
{% set taskToken = payload.get('TaskToken', '') %}
{% set old_minions = payload.get('OldMinions', []) %}
{% set saltenv = salt['config.get']('env') %}
{% set cb_profile = payload.get('profile', 'pod-scaler') %}

{% for minion in old_minions %}
{{ minion }}_trigger_drop_node:
  salt.state:
    - tgt: '{{ minion }}'
    - tgt_type: glob
    - sls: elk.plm.drop_node
    - saltenv: {{ saltenv }}
  
{{ minion }}_send_failure:
  salt.runner:
    - name: step_callback.send_failure
    - token: {{ taskToken }}
    - error: "minion {{ minion }} failed orchestration"
    - profile: {{cb_profile}}
    - onfail:
      - salt: {{ minion }}_trigger_drop_node
{% endfor %}

{% if not old_minions|length %}
send_failure:
  salt.runner:
    - name: step_callback.send_failure
    - token: {{ taskToken }}
    - error: "error: no minions provided"
    - profile: {{cb_profile}}
{% else %}
send_success:
  salt.runner:
    - name: step_callback.send_success
    - token: {{ taskToken }}
    - output: {{ {'Minions': old_minions } | json }}
    - profile: {{cb_profile}}
    - require:
{% for minion in old_minions %} 
      - salt: {{ minion }}_trigger_drop_node
{% endfor %}
{% endif %}
