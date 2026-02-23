{% set payload = salt['pillar.get']('sqs_data', {}) %}
{% set taskToken = payload.get('TaskToken', '') %}
{% set pod_name = payload.get('PodName', '') %}
{% set minion = payload.get('Minion') %}

{% set cb_profile = payload.get('profile', 'pod-scaler') %}

{% if pod_name != '' %}
{% set query = 'salt-key -a {pod_name}-*plm* -y'.format(pod_name=pod_name) %}
{% if minion %}
{% set query = 'salt-key -a {minion} -y'.format(minion=minion) %}
{% endif %}
{% set accept = salt['cmd.run'](query) %}
{% set minions = salt['saltutil.runner']('plm_migration_runners.get_accepted_minions', [accept]) %}
{% do salt.log.debug(accept) %}

{% if 'does not match' not in accept %}
send_success:
  salt.runner:
    - name: step_callback.send_success
    - token: {{ taskToken }}
    - output: {{ {'approved': accept, 'Minions': minions, 'MinionsStr': minions | join(",")} | json }}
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
