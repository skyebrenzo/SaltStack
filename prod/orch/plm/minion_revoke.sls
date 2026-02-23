{% set payload = salt['pillar.get']('sqs_data', {}) %}
{% set taskToken = payload.get('TaskToken', '') %}
{% set pod_name = payload.get('PodName', '') %}
{% set minion = payload.get('Minion') %}

{% set cb_profile = payload.get('profile', 'pod-scaler') %}

{% if minion %}
{% set query = 'salt-key -d {minion} -y'.format(minion=minion) %}
{% set accept = salt['cmd.run'](query) %}
{% do salt.log.debug(accept) %}

{% if 'does not match' not in accept %}
send_success:
  salt.runner:
    - name: step_callback.send_success
    - token: {{ taskToken }}
    - output: {{ {'approved': accept} | json }}
    - profile: {{cb_profile}}
{% else %}
send_failure:
  salt.runner:
    - name: step_callback.send_failure
    - token: {{ taskToken }}
    - error: "error: failed to approve minion"
    - profile: {{cb_profile}}
{% endif %}
{% endif %}
