{% from 'common/env_vars.sls' import env,stype,hostname,domain %}
{% from 'hadoop/inc.sls' import hadoop_user,hadoop_group,hbase_user,hbase_group,
                                hadoop_install_dir,hbase_install_dir,
                                ha_namenode,ha_nn1,ha_nn2 %}

#-------------------------------------------------------------------------------
# Init ZK for Failover
#-------------------------------------------------------------------------------
{% if ha_namenode and hostname == ha_nn1 %}

hadoop_ha_zk_init:
  cmd.run:
    - name: {{ hadoop_install_dir }}/bin/hdfs zkfc -formatZK
    - runas: {{ hadoop_user }}

{% endif %}

fix_empty_state_zk:
  cmd.run:
    - name: /bin/true
    - unless: /bin/true