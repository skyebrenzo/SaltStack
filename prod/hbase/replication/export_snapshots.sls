{% from 'common/env_vars.sls' import env,stype %}
{% from 'hadoop/inc.sls' import hadoop_install_dir %}

{% from 'hbase/replication/inc.sls' import  hbase_shell,hbase_bin_dir,hbase_log_dir,hbase_user,
            hbase_replication_peer_hdfs_name_node %}

{% set hdfs_peer_snapshot_dir = hbase_replication_peer_hdfs_name_node + '/.hbase_snapshots' %}

{% if stype == 'hmaster' or 'hmaster' in stype %}

hbase_replication_export_snapshots_ensure_hdfs_snapshot_dir_exists_on_peer:
  cmd.run:
    - name: {{ hadoop_install_dir }}/bin/hadoop   fs -mkdir -p  {{ hdfs_peer_snapshot_dir }}
    - runas: {{ hbase_user }}
    - use_vt: True
    - unless: {{ hadoop_install_dir }}/bin/hadoop fs -test  -d  {{ hdfs_peer_snapshot_dir }}


hbase_replication_export_snapshots:
  cmd.run:
    # need pipefail option, to trap any errors in pipe not just last command
    # under time pressure else would spike on logging and mulitprocessing with pythonr/ruby/java
    - name: /bin/bash -o pipefail -c '{{ hbase_bin_dir }}/export_snapshots.py | parallel --no-notice'
    - runas: {{ hbase_user }}
    - use_vt: True

{% endif %}
