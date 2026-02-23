##==============================================================================
##  State to deploy the new keystore to pod.
##
##  Based on the following confluence page
##     ES Security - Certificates - Deployment
##     URL : https://perzoinc.atlassian.net/wiki/spaces/ES/pages/147728812/ES+Security+-+Certificates+-+Deployment
##
##==============================================================================

include:
  - utility.state.refresh
  - pod.stop
  - pod.force_stop
  - tomcat.config
  - nginx.config
  - mongo.config
  - kafka.config
  - solr.config
  - xpod.config
  - hadoop.hadoop_config
  - hadoop.hbase_config
  - wenger.install
  - zk.start
  - mongo.start
  - agent.delete_artefacts
  - agent
  - pod.start
  - infra.hosts.os.patches.truststore
