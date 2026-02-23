{% set payload = salt['pillar.get']('sqs_data', {}) %}
{% set taskToken = payload.get('TaskToken', '') %}
{% set pod_name = payload.get('PodName', '') %}
{% set saltenv = salt['config.get']('env') %}
{% set old_minions = payload.get('OldMinions', []) %}
{% set cb_profile = payload.get('profile', 'pod-scaler') %}
{% set minion_count = new_minions|length %}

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

drop_nodes:
    salt.state:
    - tgt: {{ target }}
    - tgt_type: compound
    - sls: zk.plm.drop_node
    - pillar: {{ {'data': minions } | json }}
    - saltenv: {{ saltenv }}



{% set check_quorum_healthy = salt['cmd.run']('ssh {minion} /opt/zookeeper/bin/zkCli.sh config | grep server\. | wc -l'.format(minion=minions[0])) %}

send_failure:
  salt.runner:
    - name: step_callback.send_failure
    - token: {{ taskToken }}
    - error: "error: failed to run drop legacy nodes"
    - profile: {{cb_profile}}
    - onfail: 
      - salt: drop_nodes

{% if check_quorum_healthy == minion_count %}

clean_send_success:
  salt.runner:
    - name: step_callback.send_success
    - token: {{ taskToken }}
    - output: {{ {'Minions': minions, 'Complete': true} | json }}
    - profile: {{cb_profile}}
    - require:
      - salt: drop_nodes

{% elif check_quorum_healthy > minion_count %}
retry_send_success:
  salt.runner:
    - name: step_callback.send_success
    - token: {{ taskToken }}
    - output: {{ {'Minions': minions, 'Complete': false} | json }}
    - profile: {{cb_profile}}
    - require:
      - salt: drop_nodes
{% endif %}
{% endif %} 
{% endif %} 
