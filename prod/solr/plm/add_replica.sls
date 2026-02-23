{% from 'common/env_vars.sls' import env,hostname %}
{% set data = salt['pillar.get']('data', {}) %}
{% set collection = data.get('Collection', '')  %}
{% set new_node = data.get('NewNode', '') %}
{% set rid = data.get('Requestid', '') %}
solr_add_replica:
  cmd.run:
    - name: >- 
        curl -sk -XGET "https://localhost:8883/solr/admin/collections?&action=ADDREPLICA&collection={{ collection }}&shard=shard1&node={{ new_node }}.symphony.com:8883_solr&async={{ rid }}&wt=json"
