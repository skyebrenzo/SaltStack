{% from 'common/env_vars.sls' import env,stype,hostname,domain %}
{% from 'hadoop/inc.sls' import hadoop_user,hadoop_group,hbase_user,hbase_group,
                                hadoop_install_dir,hbase_install_dir,
                                ha_namenode,ha_nn1,ha_nn2 %}

hadoop_ha_jn_scp_rm_last:
  cmd.run:
    - name: rm -rf /data/dfs/jn.last
    - runas: {{ hadoop_user }}
    - unless: test ! -d /data/dfs/jn

hadoop_ha_jn_scp_mv_last:
  cmd.run:
    - name: mv /data/dfs/jn /data/dfs/jn.last
    - runas: {{ hadoop_user }}
    - unless: test ! -d /data/dfs/jn

hadoop_ha_jn_scp:
  cmd.run:
    - name: scp -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -r {{ ha_nn1 }}:/data/dfs/jn /data/dfs/jn
    - runas: {{ hadoop_user }}

