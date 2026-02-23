{% set payload = salt['pillar.get']('sqs_data', {}) %}
{% set taskToken = payload.get('TaskToken', '') %}
{% set pod_name = payload.get('PodName', '') %}
{% set Zleader = payload.get('ZkLeader', '') %}
{% set new_minions = payload.get('SaltMinions', []) %}
{% set saltenv = salt['config.get']('env') %}
{% set cb_profile = payload.get('profile', 'pod-scaler') %}

{% do salt.log.debug(pod_name) %}
{% if not new_minions|length %}
{{pod_name}}_send_failure:
  salt.runner:
    - name: step_callback.send_failure
    - token: {{ taskToken }}
    - error: "failed finding new minions for pod {{ pod_name }}"
    - profile: {{cb_profile}}
{% else %}
{% for minion in new_minions %}
{{ minion }}_node_status:
  salt.state:
    - tgt: '{{ minion }}'
    - tgt_type: glob
    - sls: zk.plm.new_node_status
    - saltenv: {{ saltenv }}
    - pillar:
        data: {{ {'Zleader': Zleader } | json }}    
{% endfor %}

send_failure:
  salt.runner:
    - name: step_callback.send_failure
    - token: {{ taskToken }}
    - error: "error: not all minions connected to zookeeper leader"
    - profile: {{ cb_profile }}
    - onfail:
{% for minion in new_minions %}
      - salt: {{minion}}_node_status
{% endfor %}

send_success:
  salt.runner:
    - name: step_callback.send_success
    - token: {{ taskToken }}
    - output: {{ {'IsNodesJoined': new_minions } | json }}
    - profile: {{ cb_profile }}
    - require:
{% for minion in new_minions %}
      - salt: {{ minion }}_node_status
{% endfor %}
{% endif %}
