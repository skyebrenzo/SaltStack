{% from 'common/env_vars.sls' import env,hostname %}
{% set data = salt['pillar.get']('data', {}) %}
{% set old_node = data.get('OldNode', '')  %}
{% set new_node = data.get('NewNode', '') %}
{% set rid = data.get('Requestid', '') %}
solr_replace_node:
  cmd.run:
    - name: >- 
        curl -sk -XGET "https://localhost:8883/solr/admin/collections?&action=REPLACENODE&source={{ old_node }}.symphony.com:8883_solr&target={{ new_node }}.symphony.com:8883_solr&async={{ rid }}&wt=json"
