{% set payload = salt['pillar.get']('sqs_data', {}) %}
{% set taskToken = payload.get('TaskToken', '') %}
{% set pod_name = payload.get('PodName', '') %}
{% set old_minions = payload.get('OldMinions', []) %}
{% set saltenv = salt['config.get']('env') %}
{% set cb_profile = payload.get('profile', 'pod-scaler') %}

{% if pod_name != '' %}

{% if not old_minions|length %}
{{pod_name}}_send_failure:
  salt.runner:
    - name: step_callback.send_failure
    - token: {{ taskToken }}
    - error: "No old_minions provided"
    - profile: {{cb_profile}}
{% else %}

{% set nodes = { 'old_nodes': old_minions, 'live_nodes': salt['cmd.shell']("curl -sk -XGET 'https://{0}:8883/solr/admin/collections?action=clusterstatus&wt=json' | jq -c .cluster.live_nodes | tr -d '[]\"' ".format(old_minions[0])) } %}
{% do salt.log.debug(nodes) %}
{% set filtered_live_nodes = salt['saltutil.runner']('plm_solr_runners.getJoinedNodes', [nodes]) %}

{% if (filtered_live_nodes|length) == (nodes['old_nodes']|length) %}
{% set nodes_joined = True %}
{% else %}
{% set nodes_joined = False %}
{% endif %}

send_success:
  salt.runner:
    - name: step_callback.send_success
    - token: {{ taskToken }}
    - output: {{ {'NodesJoined': nodes_joined} | json }}
    - profile: {{cb_profile}}
{% endif %}
{% endif %}
