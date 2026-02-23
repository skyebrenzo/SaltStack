{% from 'monitor/common/inc.sls' import telegraf_enable %}
{% from 'common/env_vars.sls' import pod_config %}
{% set gke_migrated = salt['pillar.get'](pod_config + ':gke_migrated', False) %}
include:
  - monitor.client.sensu.utils.silence
  - monitor.datadog.downtime_minion_1h
  - zk.start
  - mongo.start
  - hadoop.start
  - kafka.start
{% if not gke_migrated %}
  - nginx.start
  - symphony.start
{% endif %}
  - solr.start
  - elk.elasticsearch.start
  - elk.logstash.start
{% if not gke_migrated %}
  - xpod.start
  - dlp-api.start
{% if telegraf_enable %}
  - monitor.client.telegraf.start
{% endif %}
  - monitor.client.sensu.restart
  - monitor.datadog.restart
{% endif %}
