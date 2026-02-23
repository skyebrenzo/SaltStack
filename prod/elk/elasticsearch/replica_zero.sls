{% from 'common/env_vars.sls' import allinone,allinone_ha %}

{% if allinone and not allinone_ha %}

elk_elasticsearch_replica_zero:
  cmd.run:
    - name: >-
        curl -XPUT http://127.0.0.1:9200/_settings?pretty -d '{ "index": {"number_of_replicas":0}}'

{% endif %}

