{% set data = salt['pillar.get']('data', {}) %}
{% set routing_mode = "all" if data.get('Enable', none) else "none" %}

elasticsearch_update_shard_rebalance:
  cmd.run:
    - name: >- 
        curl -XPUT localhost:9200/_cluster/settings -d '{
          "transient" : {
            "cluster.routing.rebalance.enable" : "{{ routing_mode }}"
          } 
        }'
