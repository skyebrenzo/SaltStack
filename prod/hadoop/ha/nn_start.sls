{% from 'common/env_vars.sls' import env,stype,hostname,domain %}
{% from 'hadoop/inc.sls' import hadoop_user,hadoop_group,hbase_user,hbase_group,
                                hadoop_install_dir,hbase_install_dir,
                                ha_namenode,ha_nn1,ha_nn2 %}

#-------------------------------------------------------------------------------
# Tasks for NN1 and NN2
#-------------------------------------------------------------------------------
{% if ha_namenode and ( hostname == ha_nn1 or hostname == ha_nn2 ) %}

hadoop_ha_nn_start:
  cmd.run:
    - name: {{ hadoop_install_dir }}/sbin/hadoop-daemon.sh start namenode
    - runas: {{ hadoop_user }}

{% endif %}

