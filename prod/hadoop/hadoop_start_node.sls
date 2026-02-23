{% from 'common/env_vars.sls' import stype,allinone_ha,hostname %}
{% from 'hadoop/inc.sls' import hadoop_user,hadoop_group,hbase_user,hbase_group,
                                hadoop_install_dir,hbase_install_dir,
                                ha_namenode,ha_nn1,ha_nn2 %}

{# only run this state on hadoop/hbase nodes #}
{% if stype == 'hmaster' or 'hmaster' in stype or
      stype == 'hslave' or 'hslave' in stype %} #{

{# Section 1: only for 3M or Clustered #}
{% if allinone_ha %} #{


{# --- NameNode --- #}

{# check to start NN on HA namenodes (e.g. aha1 or aha3) #}
{% if ha_namenode and ( hostname == ha_nn1 or hostname == ha_nn2 ) %}

hadoop_start_node_ha_namenode:
  cmd.run:
    - name: . ~/.bashrc; {{ hadoop_install_dir }}/sbin/hadoop-daemon.sh start namenode
    - runas: {{ hadoop_user }}

hadoop_start_node_zkfailover:
  cmd.run:
    - name: . ~/.bashrc; {{ hadoop_install_dir }}/sbin/hadoop-daemon.sh start zkfc
    - runas: {{ hadoop_user }}

{# check to start NN on non-HA namenode (e.g. aha1 only) #}
{% elif stype == 'hmaster' or 'hmaster' in stype %}

hadoop_start_node_namenode:
  cmd.run:
    - name: . ~/.bashrc; {{ hadoop_install_dir }}/sbin/hadoop-daemon.sh start namenode
    - runas: {{ hadoop_user }}

{% endif %}


{# --- JournalNode --- #}

{# check to start JN on all nodes of HA namenode pod #}
{% if ha_namenode %}

hadoop_start_node_journalnode:
  cmd.run:
    - name: . ~/.bashrc; {{ hadoop_install_dir }}/sbin/hadoop-daemon.sh start journalnode
    - runas: {{ hadoop_user }}

{% endif %}


{# --- ResourceManager --- #}

{# check to start RM only on the single master node of pod #}
{% if stype == 'hmaster' or 'hmaster' in stype %}

hadoop_start_node_resourcemanager:
  cmd.run:
    - name: . ~/.bashrc; {{ hadoop_install_dir }}/sbin/yarn-daemon.sh start resourcemanager
    - runas: {{ hadoop_user }}

{% endif %}


{# --- Common Services --- #}

hadoop_start_node_datanode:
  cmd.run:
    - name: . ~/.bashrc; {{ hadoop_install_dir }}/sbin/hadoop-daemon.sh start datanode
    - runas: {{ hadoop_user }}

hadoop_start_node_nodemanager:
  cmd.run:
    - name: . ~/.bashrc; {{ hadoop_install_dir }}/sbin/yarn-daemon.sh start nodemanager
    - runas: {{ hadoop_user }}


{# Section 2: only for 1M #}
{% else %}

hadoop_service_start:
  service.running:
    - name: hadoop

{% endif %} #} #allinone_ha

{% endif %} #} #stype
