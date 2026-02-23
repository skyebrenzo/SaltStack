include:
  - utility.state.refresh
  - monitor.client.sensu.utils.silence
  - patches.SRE-518.stop
  - patches.SRE-518.force_stop
  - wenger.install
  - zk.start
  - patches.SRE-518.hadoop_certs
  - hadoop.hadoop_start
  - hadoop.hadoop_wait
  - patches.SRE-518.hbase_certs
  - hadoop.hbase_start
  - patches.SRE-518.mongo
  - mongo.start
  - patches.SRE-518.solr
  - solr.start
  - patches.SRE-518.validate_before_tomcat
  - patches.SRE-518.tomcat
  - tomcat.start
  - nginx.start
  - xpod.config_common
  - xpod.config_client
  - nginx.start
  - elk.logstash.start
  - monitor.client.sensu.restart
  - monitor.client.telegraf.start
  - infra.security.keystore.validate


{% set xpod_client = salt['grains.get']('xpod_client', False) %}
{% if xpod_client %}
check_tomcat_socket:
  cmd.run:
    - name: "curl -sSIk --connect-timeout 3 https://$(hostname):8443"
    - retry:
        attempts: 20
        interval: 30

symphony_xpod_start_client:
  service.running:
    - name: xpod-client
    - enable: False
{% endif %}
