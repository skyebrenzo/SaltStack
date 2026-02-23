{% from 'common/env_vars.sls' import env,stype,hostname,domain %}
{% from 'hadoop/inc.sls' import hadoop_user,hadoop_group,hbase_user,hbase_group,
                                hadoop_install_dir,hbase_install_dir,
                                ha_namenode,ha_nn1,ha_nn2 %}

#-------------------------------------------------------------------------------
# Tasks for NN1
#-------------------------------------------------------------------------------
{% if ha_namenode and hostname == ha_nn1 %}

hadoop_ha_jn_stop_nn1:
  cmd.run:
    - name: {{ hadoop_install_dir }}/sbin/hadoop-daemon.sh stop namenode
    - runas: {{ hadoop_user }}

hadoop_ha_jn_init:
  cmd.run:
    - name: {{ hadoop_install_dir }}/bin/hdfs namenode -initializeSharedEdits
    - runas: {{ hadoop_user }}

hadoop_ha_jn_start_nn1:
  cmd.run:
    - name: {{ hadoop_install_dir }}/sbin/hadoop-daemon.sh start namenode
    - runas: {{ hadoop_user }}

{% endif %}

fix_empty_state_jn:
  cmd.run:
    - name: /bin/true
    - unless: /bin/true
