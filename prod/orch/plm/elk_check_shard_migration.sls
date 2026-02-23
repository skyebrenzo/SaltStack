{% set payload = salt['pillar.get']('sqs_data', {}) %}
{% set taskToken = payload.get('TaskToken', '') %}
{% set old_minions = payload.get('OldMinions', []) %}
{% set cb_profile = payload.get('profile', 'pod-scaler') %}

{% if old_minions|length %}

{% set migrationCompleted = { 'flag': True } %} 

{% set shards_node_location = salt['cmd.run']("curl -sk -XGET "+old_minions[0]+":9200/_cat/shards?h=node") %}
{% set nodes_with_shards = salt['saltutil.runner']('plm_elk_runners.getNodesWithShards', [shards_node_location]) %}

{% set shards_state = salt['cmd.run']("curl -sk -XGET "+old_minions[0]+":9200/_cat/shards?h=st") %}
{% set shards_state_list = shards_state.split('\n') %}

{% if ('UNASSIGNED' in shards_state_list) or ('INITIALIZING' in shards_state_list) %}
send_failure:
  salt.runner:
    - name: step_callback.send_failure
    - token: {{ taskToken }}
    - error: shards not healthy
    - profile: {{cb_profile}}

{% else %}
{% for minion in old_minions %}
{% if (minion in nodes_with_shards) %}
{% if migrationCompleted.update({'flag':False}) %}{% endif %} 
{% endif %}
{% endfor %}

{% if 'RELOCATING' in shards_state_list %}
{% if migrationCompleted.update({'flag':False}) %}{% endif %} 
{% endif %}

send_success:
  salt.runner:
    - name: step_callback.send_success
    - token: {{ taskToken }}
    - output: {{ {'migrationCompleted': migrationCompleted.flag } | json }}
    - profile: {{cb_profile}}
{% endif %}
{% endif %}
