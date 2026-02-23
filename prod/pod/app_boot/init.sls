include:
  - mongo.copy_migration_file
  - monitor.client.sensu.utils.silence
  - monitor.datadog.downtime_minion_1h
  - zk.config_gen2
  - zk.config_load
  - hadoop.hbase_stop
  - hadoop.force_hbase_stop
  - hadoop.hadoop_stop
  - hadoop.hadoop_start
  - hadoop.hbase_start
  - pod.boot.hbase
  - tomcat.stop
  - mongo.create_collections
  - mongo.create_entities
  - mongo.create_keymanager
  - mongo.create_ceservice
  - solr.stop
  - solr.start
  - solr.config_zk
  - solr.collections_creation
  - solr.core_reload
  - release.mongo_scripts
  {% if salt['environ.get']('BIGTABLE_ENABLED') != 'true' %}
  - release.hbase_scripts
  {% endif %}
  - release.set_pubnub_keys
  - release.set_pubnub_app_keys
  - symphony.start
  - monitor.datadog
