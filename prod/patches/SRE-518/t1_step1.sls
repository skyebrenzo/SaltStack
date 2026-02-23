include:
  - utility.state.refresh
  - monitor.client.sensu.utils.silence
  - patches.SRE-518.stop
  - patches.SRE-518.force_stop
  - wenger.install
  - zk.start
  - patches.SRE-518.hadoop_certs
  - patches.SRE-518.hbase_certs
  - patches.SRE-518.mongo
  - patches.SRE-518.solr
  - patches.SRE-518.tomcat
  - xpod.config_common
  - xpod.config_client

{% from 'common/env_vars.sls' import stype %}
{% if stype == 'zookeeper' or 'zookeeper' in stype %}
check_zk_before_tomcat:
  cmd.run:
    - name: "nc -v $(hostname) 2181 <<<Q"
    - retry:
        attempts: 10
        interval: 30
{% endif %}
