# Contains all the state to fix the /data volume from GCP

include:
  - cloud-endurance.perms
  - security.init
  - security.perms
  - zk.start
  - pod.boot.zk
  - zk.config_gen2
  - zk.config_load
  - solr.config
  - solr.config_zk
  - hadoop.hadoop_config
  - hadoop.hadoop_start
  - hadoop.hadoop_wait
  - hadoop.hbase_config
  - xpod.config_common
  - xpod.config_client
  - tomcat.config
  - mongo.start
  - cloud-endurance.migrate_mongo_rs
  - nginx.config
  - elk.elasticsearch.config
  - elk.logstash.config
  - pod.start
