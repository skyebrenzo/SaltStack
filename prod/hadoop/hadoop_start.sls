{% from 'common/env_vars.sls' import stype,allinone_ha %}
{% from 'hadoop/inc.sls' import hadoop_user,hadoop_group,hbase_user,hbase_group,
                                hadoop_install_dir,hbase_install_dir,
                                ha_namenode,ha_nn1,ha_nn2 %}

{% if stype == 'hmaster' or 'hmaster' in stype %} #{

{% if allinone_ha %} #{

hadoop_hdfs_start:
  cmd.run:
    - name: . ~/.bashrc; {{ hadoop_install_dir }}/sbin/start-dfs.sh
    - runas: {{ hadoop_user }}

hadoop_yarn_start:
  cmd.run:
    - name: . ~/.bashrc; {{ hadoop_install_dir }}/sbin/start-yarn.sh
    - runas: {{ hadoop_user }}

{% else %}

hadoop_service_start:
  service.running:
    - name: hadoop
    - enable: False
    - full_restart: True

{% endif %} #}

{% endif %} #}

fix_empty_state_hadoop_start:
  cmd.run:
    - name: /bin/true
    - unless: /bin/true
