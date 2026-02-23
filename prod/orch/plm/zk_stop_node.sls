{% set payload = salt['pillar.get']('sqs_data', {}) %}
{% set taskToken = payload.get('TaskToken', '') %}
{% set pod_name = payload.get('PodName', '') %}
{% set saltenv = salt['config.get']('env') %}
{% set old_minions = payload.get('OldMinions', []) %}
{% set cb_profile = payload.get('profile', 'pod-scaler') %}

{% do salt.log.debug(pod_name) %}

{% if pod_name != '' %}
{% set target = salt['pillar.get']('target', 'G@stype:zookeeper and G@pod_name:{pod_name}'.format(pod_name=pod_name)) %}
{% set minions = old_minions %}

{% if not minions|length %}
{{pod_name}}_send_failure:
  salt.runner:
    - name: step_callback.send_failure
    - token: {{ taskToken }}
    - error: "failed finding minions for pod {{ pod_name }}"
    - profile: {{cb_profile}}
{% else %}

stop_nodes:
    salt.state:
    - tgt: target
    - tgt_type: compound
    - sls: zk.plm.stop_node
    - pillar: {{ {'data': minions } | json }}
    - saltenv: {{ saltenv }}


send_failure:
  salt.runner:
    - name: step_callback.send_failure
    - token: {{ taskToken }}
    - error: "error: failed to stop legacy nodes"
    - profile: {{cb_profile}}
    - onfail: 
      - salt: stop_node

send_success:
  salt.runner:
    - name: step_callback.send_success
    - token: {{ taskToken }}
    - output: {{ {'Minions': minions } | json }}
    - profile: {{cb_profile}}
    - require:
      - salt: stop_node

{% endif %}
{% endif %} 