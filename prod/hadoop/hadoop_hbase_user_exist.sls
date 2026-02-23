user_hadoop_exist:
  cmd.run:
    - name: id "hadoop" &>/dev/null && test /opt/hadoop/bin/hdfs
    - runas: root

user_hbase_exist:
  cmd.run:
    - name: id "hbase" &>/dev/null && test /opt/hbase/bin/hbase
    - runas: root