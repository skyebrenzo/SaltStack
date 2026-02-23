{% set payload = salt['pillar.get']('sqs_data', {}) %}
{% set taskToken = payload.get('TaskToken', '') %}
{% set pod_name = payload.get('PodName', '') %}
{% set saltenv = salt['config.get']('env') %}
{% set new_minions = payload.get('NewMinions', []) %}
{% set cb_profile = payload.get('profile', 'pod-scaler') %}
{% set minion_count = new_minions|length %}

{% do salt.log.debug(pod_name) %}

{% if pod_name != '' %}
{% set target = salt['pillar.get']('target', 'G@stype:zookeeper and G@pod_name:{pod_name}'.format(pod_name=pod_name)) %}
{% set minions = new_minions %}

{% set zk_minions = {} %}

{% set zk_minions = salt['saltutil.runner']('plm_zk_runners.get_zkid', [minion]) %}


{% if not minions|length %}
{{pod_name}}_send_failure:
  salt.runner:
    - name: step_callback.send_failure
    - token: {{ taskToken }}
    - error: "failed finding minions for pod {{ pod_name }}"
    - profile: {{cb_profile}}
{% else %}

add_nodes:
    salt.state:
    - tgt: {{ target }}
    - tgt_type: compound
    - sls: zk.plm.add_node
    - pillar: {{ {'data': zk_minions} | json }}
    - saltenv: {{ saltenv }}

{% set check_quorum_healthy = salt['cmd.shell']('ssh {minion} /opt/zookeeper/bin/zkCli.sh config | grep server\. | wc -l'.format(minion=minions[0])) %}
{% set IsQuorumHealthy = salt['saltutil.runner']('plm_zk_runners.zk_health_check',[check_quorum_healthy])%}
send_failure:
  salt.runner:
    - name: step_callback.send_failure
    - token: {{ taskToken }}
    - error: "error: failed to update plm nodes into cluster"
    - profile: {{cb_profile}}
    - onfail: 
      - salt: add_nodes

{% if IsQuorumHealthy == minion_count*2 %}

send_success:
  salt.runner:
    - name: step_callback.send_success
    - token: {{ taskToken }}
    - output: {{ {'IsQuorumHealthy': true } | json }}
    - profile: {{cb_profile}}

{% elif IsQuorumHealthy == minion_count %}
send_success:
  salt.runner:
    - name: step_callback.send_success
    - token: {{ taskToken }}
    - output: {{ {'IsQuorumHealthy': false } | json }}
    - profile: {{cb_profile}}

{% else %}      
send_failure:
  salt.runner:
    - name: step_callback.send_failure
    - token: {{ taskToken }}
    - error: "error: Quorum count is less than additional nodes - check leader for node join failure"
    - profile: {{cb_profile}}
{% endif %}
{% endif %} 
{% endif %}
