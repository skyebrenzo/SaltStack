{% from 'common/env_vars.sls' import env,stype,os,hostname,domain with context %}

force_hbase_master_absent:
  process.absent:
    - name: HMaster

force_hbase_region_server_absent:
  process.absent:
    - name: HRegionServer

force_hbase_master_kill:
  cmd.run:
    - name: kill -9 "`ps -ef | grep HMaster | grep -v grep | awk '{print $2}'`"; echo
    - runas: root
    - unless: test -z "`ps -ef | grep HMaster | grep -v grep`"

force_hbase_region_server_kill:
  cmd.run:
    - name: kill -9 "`ps -ef | grep HRegionServer | grep -v grep | awk '{print $2}'`"; echo
    - runas: root
    - unless: test -z "`ps -ef | grep HRegionServer | grep -v grep`"

