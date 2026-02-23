{% set payload = salt['pillar.get']('sqs_data', {}) %}
{% set taskToken = payload.get('TaskToken', '') %}
{% set pod_name = payload.get('PodName', '') %}
{% set saltenv = salt['config.get']('env') %}
{% set cb_profile = payload.get('profile', 'pod-scaler') %}

{% do salt.log.debug(pod_name) %}

{% if pod_name != '' %}
{% set target = salt['pillar.get']('target', 'G@stype:zookeeper and G@pod_name:{pod_name}'.format(pod_name=pod_name)) %}
{% set minions = salt["salt_infra.get_minions"](target, timeout=30) %}

{% if not minions|length %}
{{ pod_name }}_send_failure:
  salt.runner:
    - name: step_callback.send_failure
    - token: {{ taskToken }}
    - error: "failed finding minions for pod {{ pod_name }}"
    - profile: {{cb_profile}}
{% endif %}

{% for minion in minions %}
{{ minion }}_zk_config:
  salt.state:
    - tgt: '{{ minion }}'
    - tgt_type: glob
    - sls:
      - zk.config_gen2
      - zk.config_load
    - saltenv: {{ saltenv }}

{{ minion }}_send_failure:
  salt.runner:
    - name: step_callback.send_failure
    - token: {{ taskToken }}
    - error: "minion {{ minion }} failed orchestration"
    - profile: {{cb_profile}}
    - onfail:
      - salt: {{ minion }}_zk_config
{% endfor %}

send_success:
  salt.runner:
    - name: step_callback.send_success
    - token: {{ taskToken }}
    - output: {{ {'Minions': minions } | json }}
    - profile: {{cb_profile}}
    - require:
{% for minion in minions %} 
      - salt: {{ minion }}_zk_config
{% endfor %}

{% endif %}
