{# Description: stops all POD services on a single instance/node #}
include:
  - monitor.client.sensu.utils.silence
  - monitor.datadog.downtime_minion_1h
  - monitor.client.sensu.stop
  - monitor.datadog.stop
  - dlp-api.stop
  - xpod.stop
  - elk.kibana.stop
  - elk.logstash.stop
  - elk.elasticsearch.stop
  - solr.stop
  - symphony.stop
  - nginx.stop
  - kafka.stop
  - hadoop.stop_node
  - mongo.stop
  - zk.stop
