# This state will configure the new pod with the updated data.

include:
  - zk.start
  - zk.config_gen2
  - zk.config_load
  - solr.config
  - hadoop.hadoop_config
  - hadoop.hadoop_start
  - hadoop.hadoop_wait
  - hadoop.hbase_config
  - hadoop.hbase_start
  - tomcat.config
  - mongo.config
  - nginx.config
  - mongo.start
  - solr.start
  - nginx.start
  - cloud-endurance.migrate_mongo_rs
  - hadoop.hadoop_wait
  - tomcat.start
  - xpod.config_client
  - xpod.start
  - elk.elasticsearch.config
  - elk.logstash.config
