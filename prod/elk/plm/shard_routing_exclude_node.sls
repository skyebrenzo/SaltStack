{% set data = salt['pillar.get']('minions', {}) %}
{% set minions = data.get('Minions', '') %}

elasticsearch_shard_routing_exclude:
  cmd.run:
    - name: >- 
        curl -XPUT localhost:9200/_cluster/settings -d '{
          "transient" : {
            "cluster.routing.allocation.exclude._name" : "{{ minions }}"
          } 
        }'
