{% from 'common/env_vars.sls' import env,stype,os,hostname,domain with context %}

hbase_master_absent:
  process.absent:
    - name: HMaster

hbase_region_server_absent:
  process.absent:
    - name: HRegionServer

hadoop_node_manager_absent:
  process.absent:
    - name: NodeManager

hadoop_resource_manager_absent:
  process.absent:
    - name: ResourceManager

hadoop_journal_node_absent:
  process.absent:
    - name: JournalNode

hadoop_data_node_absent:
  process.absent:
    - name: DataNode

hadoop_name_node_absent:
  process.absent:
    - name: NameNode

hbase_master_kill:
  cmd.run:
    - name: kill -9 "`ps -ef | grep HMaster | grep -v grep`"; echo
    - runas: root
    - unless: test -z "`ps -ef | grep HMaster | grep -v grep`"

hbase_region_server_kill:
  cmd.run:
    - name: kill -9 "`ps -ef | grep HRegionServer | grep -v grep`"; echo
    - runas: root
    - unless: test -z "`ps -ef | grep HRegionServer | grep -v grep`"

yarn_node_manager_kill:
  cmd.run:
    - name: kill -9 "`ps -ef | grep NodeManager | grep -v grep`"; echo
    - runas: root
    - unless: test -z "`ps -ef | grep NodeManager | grep -v grep`"

hadoop_resource_manager_kill:
  cmd.run:
    - name: kill -9 "`ps -ef | grep ResourceManager | grep -v grep`"; echo
    - runas: root
    - unless: test -z "`ps -ef | grep ResourceManager | grep -v grep`"

hadoop_journal_node_kill:
  cmd.run:
    - name: kill -9 "`ps -ef | grep JournalNode | grep -v grep`"; echo
    - runas: root
    - unless: test -z "`ps -ef | grep JournalNode | grep -v grep`"

hadoop_data_node_kill:
  cmd.run:
    - name: kill -9 "`ps -ef | grep DataNode | grep -v grep`"; echo
    - runas: root
    - unless: test -z "`ps -ef | grep DataNode | grep -v grep`"

hadoop_name_node_kill:
  cmd.run:
    - name: kill -9 "`ps -ef | grep NameNode | grep -v grep`"; echo
    - runas: root
    - unless: test -z "`ps -ef | grep NameNode | grep -v grep`"

hbase_pkill:
  cmd.run:
    - name: pkill -u hbase; echo

hbase_pkill_9:
  cmd.run:
    - name: pkill -9 -u hbase; echo

hadoop_pkill:
  cmd.run:
    - name: pkill -u hadoop; echo

hadoop_pkill_9:
  cmd.run:
    - name: pkill -9 -u hadoop; echo

