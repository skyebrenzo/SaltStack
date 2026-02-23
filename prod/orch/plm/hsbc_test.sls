{% set payload = salt['pillar.get']('sqs_data', {}) %}
{% set taskToken = payload.get('TaskToken', '') %}
{% set pod_name = payload.get('PodName', '') %}
{% set action = payload.get('Action', '') %}
{% set saltenv = salt['config.get']('env') %}

{% do salt.log.debug(pod_name) %}

{% if pod_name != '' %}
{% set minions = ["hsbc-na-test-elk1b","hsbc-na-test-elk2b","hsbc-na-test-elk4b","hsbc-na-test-elk5b","hsbc-na-test-elk6b"] %}

{% if not minions|length %}
{{ pod_name }}_send_failure:
  salt.runner:
    - name: step_callback.send_failure
    - token: {{ taskToken }}
    - error: "failed finding minions for pod {{ pod_name }}"
{% endif %}

send_success:
  salt.runner:
    - name: step_callback.send_success
    - token: {{ taskToken }}
    - output: {{ {'Minions': minions } | json }}

{% endif %}
