{% from 'common/env_vars.sls' import env,hostname %}

{% set shards_node_location = salt['cmd.run']('curl -XGET localhost:9200/_cat/shards?h=node') %}
{% set shards_state = salt['cmd.run']('curl -XGET localhost:9200/_cat/shards?h=st') %}

{% set nodes_with_shards = shards_node_location.split('\n') %}
{% set shards_state_list = shards_state.split('\n') %}

{% if (hostname not in nodes_with_shards) and ('UNASSIGNED' not in shards_state_list) %}
elk_elasticsearch_drop_node:
  cmd.run:
    - name: >- 
        curl -XPOST localhost:9200/_cluster/nodes/_local/_shutdown
{% endif %}
