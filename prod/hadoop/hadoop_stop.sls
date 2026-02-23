{% from 'common/env_vars.sls' import stype,allinone_ha %}
{% from 'hadoop/inc.sls' import hadoop_install_dir,hbase_install_dir,hadoop_user,hbase_user %}

{% if stype == 'hmaster' or 'hmaster' in stype %}

{% if allinone_ha %}

hadoop_yarn_stop:
  cmd.run:
    - name: . ~/.bashrc; {{ hadoop_install_dir }}/sbin/stop-yarn.sh
    - runas: {{ hadoop_user }}
    - unless: test -z "`ps -ef | grep ResourceManager | grep -v grep`"

hadoop_hdfs_stop:
  cmd.run:
    - name: . ~/.bashrc; {{ hadoop_install_dir }}/sbin/stop-dfs.sh
    - runas: {{ hadoop_user }}
    - unless: test -z "`ps -ef | grep NameNode | grep -v grep`"

{% else %}

hadoop_service_stop:
  service.dead:
    - name: hadoop

{% endif %}

{% endif %}
