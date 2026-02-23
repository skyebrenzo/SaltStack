{% from 'common/env_vars.sls' import env,stype,hostname,domain %}
{% from 'hadoop/inc.sls' import hadoop_user,hadoop_group,hbase_user,hbase_group,
                                hadoop_install_dir,hbase_install_dir,
                                ha_namenode,ha_nn1,ha_nn2 %}

#-------------------------------------------------------------------------------
# Tasks for NN1
#-------------------------------------------------------------------------------
{% if stype == 'hmaster' or 'hmaster' in stype %}

hadoop_ha_safe_mode:
  cmd.run:
    - name: {{ hadoop_install_dir }}/bin/hdfs dfsadmin -safemode enter
    - runas: {{ hadoop_user }}

hadoop_ha_safe_checkpoint:
  cmd.run:
    - name: {{ hadoop_install_dir }}/bin/hdfs dfsadmin -saveNamespace
    - runas: {{ hadoop_user }}

{% endif %}

fix_empty_state_safe_mode:
  cmd.run:
    - name: /bin/true
    - unless: /bin/true

