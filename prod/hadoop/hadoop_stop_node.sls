{% from 'common/env_vars.sls' import stype,allinone_ha %}
{% from 'hadoop/inc.sls' import hadoop_install_dir,hbase_install_dir,hadoop_user,hbase_user %}

{% if stype == 'hmaster' or 'hmaster' in stype or
      stype == 'hslave' or 'hslave' in stype %} #{

{% if allinone_ha %}

hadoop_stop_node_namenode:
  cmd.run:
    - name: . ~/.bashrc; {{ hadoop_install_dir }}/sbin/hadoop-daemon.sh stop namenode
    - runas: {{ hadoop_user }}
    - unless: test -z "`ps -ef | grep NameNode | grep -v grep`"

hadoop_stop_node_datanode:
  cmd.run:
    - name: . ~/.bashrc; {{ hadoop_install_dir }}/sbin/hadoop-daemon.sh stop datanode
    - runas: {{ hadoop_user }}
    - unless: test -z "`ps -ef | grep DataNode | grep -v grep`"

hadoop_stop_node_journalnode:
  cmd.run:
    - name: . ~/.bashrc; {{ hadoop_install_dir }}/sbin/hadoop-daemon.sh stop journalnode
    - runas: {{ hadoop_user }}
    - unless: test -z "`ps -ef | grep JournalNode | grep -v grep`"

hadoop_stop_node_zkfailover:
  cmd.run:
    - name: . ~/.bashrc; {{ hadoop_install_dir }}/sbin/hadoop-daemon.sh stop zkfc
    - runas: {{ hadoop_user }}
    - unless: test -z "`ps -ef | grep DFSZKFailoverController | grep -v grep`"

hadoop_stop_node_resourcemanager:
  cmd.run:
    - name: . ~/.bashrc; {{ hadoop_install_dir }}/sbin/yarn-daemon.sh stop resourcemanager
    - runas: {{ hadoop_user }}
    - unless: test -z "`ps -ef | grep ResourceManager | grep -v grep`"

hadoop_stop_node_nodemanager:
  cmd.run:
    - name: . ~/.bashrc; {{ hadoop_install_dir }}/sbin/yarn-daemon.sh stop nodemanager
    - runas: {{ hadoop_user }}
    - unless: test -z "`ps -ef | grep NodeManager | grep -v grep`"

hadoop_stop_node_killall_hup:
  cmd.run:
    - name: killall -HUP -u {{ hadoop_user }} || true

hadoop_stop_node_killall:
  cmd.run:
    - name: sleep 5; killall -u {{ hadoop_user }} || true

{% else %}

hadoop_service_stop:
  service.dead:
    - name: hadoop

{% endif %}

{% endif %} #} #stype
