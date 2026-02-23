{% set payload = salt['pillar.get']('sqs_data', {}) %}
{% set taskToken = payload.get('TaskToken', '') %}
{% set old_minions = payload.get('OldMinions', []) %}
{% set saltenv = salt['config.get']('env') %}
{% set cb_profile = payload.get('profile', 'pod-scaler') %}

{% if old_minions | length %}
{% set firstMinion = old_minions[0] %}

trigger_shard_routing_exclude_node:
  salt.state:
    - tgt: '{{ firstMinion }}'
    - tgt_type: glob
    - sls: elk.plm.shard_routing_exclude_node
    - saltenv: {{ saltenv }}
    - pillar:
        minions: {{ {'Minions': old_minions | join(",")} | json }}

send_failure:
  salt.runner:
    - name: step_callback.send_failure
    - token: {{ taskToken }}
    - error: "minions {{ old_minions }} failed orchestration"
    - profile: {{cb_profile}}
    - onfail:
      - salt: trigger_shard_routing_exclude_node

send_success:
  salt.runner:
    - name: step_callback.send_success
    - token: {{ taskToken }}
    - output: {{ {'Result': 'done' } | json }}
    - profile: {{cb_profile}}
    - require:
      - salt: trigger_shard_routing_exclude_node

{% else %}
send_failure:
  salt.runner:
    - name: step_callback.send_failure
    - token: {{ taskToken }}
    - error: "error: no minions provided"
    - profile: {{cb_profile}}
{% endif %}
