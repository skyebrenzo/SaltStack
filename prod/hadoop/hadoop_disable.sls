
hadoop_disable:
  pkg.installed:
    - name: hadoop
    - enable: False

hbase_disable:
  pkg.installed:
    - name: hbase
    - enable: False

