{% from 'hadoop/inc.sls' import hadoop_user,hadoop_group,hbase_user,hbase_group %}

hadoop_uninstall:
  pkg.removed:
    - name: hadoop

hbase_uninstall:
  pkg.removed:
    - name: hbase

# -------------------------------------------------------------------
# Fix the race condition makes group pre-exist, which will block 
# package install completely.
# -------------------------------------------------------------------
remove_hbase_user:
  user.absent:
    - name: {{ hbase_user }}

remove_hbase_group:
  group.absent:
    - name: {{ hbase_group }}

remove_hadoop_user:
  user.absent:
    - name: {{ hadoop_user }}

remove_hadoop_group:
  group.absent:
    - name: {{ hadoop_group }}