{% set payload = salt['pillar.get']('sqs_data', {}) %}
{% set taskToken = payload.get('TaskToken', '') %}
{% set pod_name = payload.get('PodName', '') %}
{% set saltenv = salt['config.get']('env') %}
{% set old_minions = payload.get('OldMinions', []) %}
{% set cb_profile = payload.get('profile', 'pod-scaler') %}

{% do salt.log.debug(pod_name) %}

{% if pod_name != '' %}
{% set minions = payload.get('NewMinions') %}

{% for minion in minions %}
{{ minion }}_trigger_update_shard_rebalance:
  salt.state:
    - tgt: '{{ minion }}'
    - tgt_type: glob
    - sls: elk.plm.update_shard_rebalance
    - saltenv: {{ saltenv }}
    - pillar:
        data: {{ payload }}
  
{{ minion }}_send_failure:
  salt.runner:
    - name: step_callback.send_failure
    - token: {{ taskToken }}
    - error: "minion {{ minion }} failed orchestration"
    - profile: {{cb_profile}}
    - onfail:
      - salt: {{ minion }}_trigger_update_shard_rebalance
{% endfor %}

send_success:
  salt.runner:
    - name: step_callback.send_success
    - token: {{ taskToken }}
    - output: {{ {'Minions': minions, 'MinionsStr': minions | join(",")} | json }}
    - profile: {{cb_profile}}
    - require:
{% for minion in minions %} 
      - salt: {{ minion }}_trigger_update_shard_rebalance
{% endfor %}

{% endif %}
