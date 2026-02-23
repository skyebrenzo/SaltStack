include:
  - zk.config_gen2
  - zk.config_load
  - mongo.create_collections
  - mongo.create_entities
  - mongo.create_keymanager
  - mongo.create_ceservice
  - mongo.create_datahose_user
  - release.mongo_scripts
  - mongo.onpremkm
  {% if salt['environ.get']('BIGTABLE_ENABLED') != 'true' %}
  - release.hbase_scripts
  {% endif %}
  - mongo.xpod_config
  - mongo.general_podInfo
  - mongo.webrtc_entitlements
  - pod.pod_users_to_directory
  - agent.import_certs
  - mongo.df2_config
  - mongo.create_harposervice
