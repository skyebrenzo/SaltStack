{% set payload = salt['pillar.get']('sqs_data', {}) %}
{% set taskToken = payload.get('TaskToken', '') %}
{% set pod_name = payload.get('PodName', '') %}
{% set old_minions = payload.get('OldMinions', []) %}
{% set saltenv = salt['config.get']('env') %}
{% set cb_profile = payload.get('profile', 'pod-scaler') %}

{% do salt.log.debug(pod_name) %}

{% if pod_name != '' %}
{% set minions = payload.get('NewMinions') %}
{% set rand = salt['random.rand_int'](1, 2048) %}
{% set request_id = 'plm-migration-{}'.format(rand) %}

{% if not minions|length or (minions|length != old_minions|length) %}
{{ pod_name }}_send_failure:
  salt.runner:
    - name: step_callback.send_failure
    - token: {{ taskToken }}
    - error: "failed finding minions for pod {{ pod_name }}"
    - profile: {{cb_profile}}
{% else %}
{% for i in range(minions|length) %}
{{ minions[i] }}_replace_node:
  salt.state:
    - tgt: '{{ old_minions[i] }}'
    - tgt_type: glob
    - sls: solr.plm.replace_node
    - pillar: {{ {'data': { 'OldNode': old_minions[i], 'NewNode': minions[i],
                            'Requestid': '{}-{}'.format(request_id, minions[i]),
                  } } | json }}
    - saltenv: {{ saltenv }}
{% endfor %}
send_success:
  salt.runner:
    - name: step_callback.send_success
    - token: {{ taskToken }}
    - output: {{ {'Minions': minions, 'RequestId': request_id } | json }}
    - profile: {{cb_profile}}
{% endif %}
{% endif %}
