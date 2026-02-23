# Contains all the state to fix the /data volume from GCP
{% set mongo_boot = salt['grains.get']('mongo_boot', False) %}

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
  - hadoop.ha.jn
  - hadoop.ha.nn2
  - hadoop.hadoop_start
  - hadoop.hadoop_wait
  - hadoop.hbase_config
  - hadoop.hbase_start
  - xpod.config_common
  - xpod.config_client
  - tomcat.config
  - mongo.start
{% if mongo_boot == True %} #{
  - cloud-endurance.migrate_mongo_rs
  - cloud-endurance.migrate_mongo_convert_ha
{% endif %} #}
  - nginx.config
  - elk.elasticsearch.config
  - elk.logstash.config
  - pod.start
