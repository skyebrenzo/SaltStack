{% set payload = salt['pillar.get']('sqs_data', {}) %}
{% set taskToken = payload.get('TaskToken', '') %}
{% set pod_name = payload.get('PodName', '') %}
{% set old_minions = payload.get('OldMinions', []) %}
{% set saltenv = salt['config.get']('env') %}
{% set cb_profile = payload.get('profile', 'pod-scaler') %}

{% do salt.log.debug(pod_name) %}

{% for minion in old_minions %}
{{ minion }}_drop_node:
  salt.state:
    - tgt: '{{ minion }}'
    - tgt_type: glob
    - sls: solr.stop
    - saltenv: {{ saltenv }}
{% endfor %}

{% if not old_minions|length %}
send_failure:
  salt.runner:
    - name: step_callback.send_failure
    - token: {{ taskToken }}
    - error: "error: no minions provided"
    - profile: {{ cb_profile }}
{% else %}
send_success:
  salt.runner:
    - name: step_callback.send_success
    - token: {{ taskToken }}
    - output: {{ {'Minions': old_minions } | json }}
    - profile: {{ cb_profile }}
    - require:
{% for minion in old_minions %} 
      - salt: {{ minion }}_drop_node
{% endfor %}
{% endif %}
