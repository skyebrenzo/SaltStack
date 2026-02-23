hbase_hbck:
  cmd.run:
    - name: /opt/hbase/bin/hbase hbck 2>&1 | grep Status:\ OK
    - runas: hbase