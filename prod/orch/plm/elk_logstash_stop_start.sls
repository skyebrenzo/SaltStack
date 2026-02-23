{% set payload = salt['pillar.get']('sqs_data', {}) %}
{% set taskToken = payload.get('TaskToken', '') %}
{% set pod_name = payload.get('PodName', '') %}
{% set action = payload.get('Action', '') %}
{% set saltenv = salt['config.get']('env') %}
{% set cb_profile = payload.get('profile', 'pod-scaler') %}

{% do salt.log.debug(pod_name) %}

{% if pod_name != '' %}
{% set target = salt['pillar.get']('target', 'G@stype:logstash and G@stype:tomcat and G@pod_name:{pod_name}'.format(pod_name=pod_name)) %}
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
{{ minion }}_logstash_start_stop:
  salt.state:
    - tgt: '{{ minion }}'
    - tgt_type: glob
{% if action == 'start' %}
    - sls: elk.logstash.start
{% else %}
    - sls: elk.logstash.stop
{% endif %}
    - saltenv: {{ saltenv }}

{{ minion }}_send_failure:
  salt.runner:
    - name: step_callback.send_failure
    - token: {{ taskToken }}
    - error: "minion {{ minion }} failed orchestration"
    - profile: {{cb_profile}}
    - onfail:
      - salt: {{ minion }}_logstash_start_stop
{% endfor %}

send_success:
  salt.runner:
    - name: step_callback.send_success
    - token: {{ taskToken }}
    - output: {{ {'Minions': minions } | json }}
    - profile: {{cb_profile}}
    - require:
{% for minion in minions %} 
      - salt: {{ minion }}_logstash_start_stop
{% endfor %}

{% endif %}
