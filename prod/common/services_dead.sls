
check_service_running_tomcat:
  cmd.run:
    - name: ps -ef | grep "tomcat" | grep -v grep

check_service_running_log_aggregator:
  cmd.run:
    - name: ps -ef | grep "log-aggregator" | grep -v grep

check_service_running_elasticsearch:
  cmd.run:
    - name: ps -ef | grep "elasticsearch" | grep -v grep

check_service_running_logstash:
  cmd.run:
    - name: ps -ef | grep "logstash" | grep -v grep

check_service_running_zookeeper:
  cmd.run:
    - name: ps -ef | grep "zookeeper" | grep -v grep

check_service_running_solr:
  cmd.run:
    - name: ps -ef | grep "solr" | grep -v grep

check_service_running_kafka:
  cmd.run:
    - name: ps -ef | grep kafka | grep -v grep

check_service_running_mongo:
  cmd.run:
    - name: ps -ef | grep mongo | grep -v grep

check_service_running_hbase:
  cmd.run:
    - name: ps -ef | grep hbase | grep -v grep

check_service_running_hadoop:
  cmd.run:
    - name: ps -ef | grep hadoop | grep -v grep

check_service_running_datanode:
  cmd.run:
    - name: ps -ef | grep datanode | grep -v grep

check_service_running_namenode:
  cmd.run:
    - name: ps -ef | grep namenode | grep -v grep

check_service_running_HRegionServer:
  cmd.run:
    - name: ps -ef | grep HRegionServer | grep -v grep

check_service_running_HMaster:
  cmd.run:
    - name: ps -ef | grep HMaster | grep -v grep

