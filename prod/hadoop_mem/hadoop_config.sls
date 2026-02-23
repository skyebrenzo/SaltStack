{% from 'common/env_vars.sls' import client_short,env,stype,os,hostname,domain,allinone,allinone_ha,
                                     pod_name,pod_defaults,pod_config,zk_quorum,public_pod,cloud_provider,
                                     java %}
{% from 'hadoop/inc.sls' import hadoop_user,hadoop_group,hbase_user,hbase_group,
                                hadoop_install_dir,hbase_install_dir,
                                hadoop_data_dir,hbase_data_dir,
                                hadoop_home_dir,hbase_home_dir,
                                ha_namenode,ha_nn1,ha_nn2,qjm_nodes %}
{% from 'common/jolokia.sls'                            import jolokia_jar,hadoop -%}
{% from 'infra/security/assets/inc.sls'                 import security_apps_dir %}
{% from 'infra/security/assets/services/tomcat/inc.sls' import truststore_pw, keystore_pw %}
{% set java_home = '/usr/lib/jvm/java' %}
{% set dfs_name_dir = '/data/dfs/nn' %}
{% set dfs_data_dir = '/data/dfs/dn' %}
{% set dfs_journal_dir = '/data/dfs/jn' %}
{% set bin_dir = '/data/bin' %}
{% set default_hmaster = client_short + '-hbase-master' %}
{% set hmaster = salt['grains.get']('hmaster', default_hmaster) + '.' + domain %}
{% set namenode_address = hmaster + ':50470' %}
{% set job_tracker_address = hmaster + ':9001' %}
{% set datanode_address = hostname + '.' + domain + ':50475' %}
{% set datanode_write_timeout = salt['pillar.get'](pod_config + ':datanode_write_timeout') %}
{% if datanode_write_timeout is not defined or datanode_write_timeout == '' %}
{% set datanode_write_timeout = salt['pillar.get'](pod_defaults + ':datanode_write_timeout') %}
{% endif %}
{% set slaves_list = salt['grains.get']('hslaves', '') %}
{% set dfs_replication_factor = salt['pillar.get'](pod_config + ':dfs_replication_factor') %}
{% if dfs_replication_factor is not defined or dfs_replication_factor == '' %}
{% if slaves_list|length <= 3 %}
{% set dfs_replication_factor = slaves_list|length %}
{% else %}
{% if public_pod %}
{% set dfs_replication_factor = 10 %}
{% else %}
{% set dfs_replication_factor = 3 %}
{% endif %}
{% endif %}
{% endif %}
# ==========================================================
# Certs & Keystores
# ==========================================================
include:
  - infra.security.assets.inc
{% set yarn_heap_size = salt['pillar.get'](pod_name + ':max_heap_size:yarn', '512') %}
{% set yarn_resource_heap_size = salt['pillar.get'](pod_name + ':max_heap_size:yarn_resource_manager', '512') %}
{% set yarn_timeline_heap_size = salt['pillar.get'](pod_name + ':max_heap_size:yarn_timeline', '512') %}
{% set yarn_node_heap_size = salt['pillar.get'](pod_name + ':max_heap_size:yarn_node_manager', '512') %}
{% set yarn_resourcemanager_opts = salt['pillar.get'](pod_config + ':yarn_resourcemanager_opts', '') %}
{% set yarn_resourcemanager_opts = yarn_resourcemanager_opts if yarn_resourcemanager_opts != None else '' %}
{% set yarn_nodemanager_opts = salt['pillar.get'](pod_config + ':yarn_nodemanager_opts', '') %}
{% set yarn_nodemanager_opts = yarn_nodemanager_opts if yarn_nodemanager_opts != None else '' %}
# ==========================================================
{% set topology = salt['pillar.get'](pod_config + ':topology') %}
{% set hadoop_heap_size = salt['pillar.get'](pod_name + ':max_heap_size:hadoop', '1000') %}
{% set hadoop_namenode_init_heap_size = salt['pillar.get'](pod_name + ':max_heap_size:hadoop_namenode_init', '1000') %}
{% set gc_hadoop_namenode_opts = salt['pillar.get'](pod_config + ':gc_hadoop_namenode_opts', '') %}
{% set gc_hadoop_namenode_opts = gc_hadoop_namenode_opts if gc_hadoop_namenode_opts != None else '' %}
{% set gc_hadoop_namenode_opts = salt['pillar.get'](pod_config + ':gc_hadoop_namenode_opts', '') %}
{% set gc_hadoop_namenode_opts = gc_hadoop_namenode_opts if gc_hadoop_namenode_opts != None else '' %}
{% set gc_hadoop_datanode_opts = salt['pillar.get'](pod_config + ':gc_hadoop_datanode_opts', '') %}
{% set gc_hadoop_datanode_opts = gc_hadoop_datanode_opts if gc_hadoop_datanode_opts != None else '' %}
{% set gc_hadoop_secondarynamenode_opts = salt['pillar.get'](pod_config + ':gc_hadoop_secondarynamenode_opts', '') %}
{% set gc_hadoop_secondarynamenode_opts = gc_hadoop_secondarynamenode_opts if gc_hadoop_secondarynamenode_opts != None else '' %}
#set GC variables for 1m, ca1x1 and allinone pods
{% if topology in ['ca_1x1','1m','allinone'] %}
{% set hadoop_heap_size = salt['pillar.get'](pod_name + ':max_heap_size:hadoop', '750') %}
{% set hadoop_namenode_init_heap_size = salt['pillar.get'](pod_name + ':max_heap_size:hadoop_namenode_init', '750') %}
{% set gc_hadoop_namenode_opts = salt['pillar.get'](pod_config + ':gc_hadoop_namenode_opts', '-XX:+UseParallelGC') %}
{% set gc_hadoop_datanode_opts = salt['pillar.get'](pod_config + ':gc_hadoop_datanode_opts', '-XX:+UseParallelGC') %}
{% set gc_hadoop_secondarynamenode_opts = salt['pillar.get'](pod_config + ':gc_hadoop_secondarynamenode_opts', '-XX:+UseParallelGC') %}
{% set yarn_nodemanager_opts = salt['pillar.get'](pod_config + ':yarn_nodemanager_opts', '-XX:+UseParallelGC') %}
{% set yarn_resourcemanager_opts = salt['pillar.get'](pod_config + ':yarn_resourcemanager_opts', '-XX:+UseParallelGC') %}
{% endif %}
 #set GC variables for ca1x3 or 3m 
{% if topology in ['ca_1x3','3m'] %}
{% set hadoop_heap_size = salt['pillar.get'](pod_name + ':max_heap_size:hadoop', '1000') %}
{% set hadoop_namenode_init_heap_size = salt['pillar.get'](pod_name + ':max_heap_size:hadoop_namenode_init', '1000') %}
{% set gc_hadoop_namenode_opts = salt['pillar.get'](pod_config + ':gc_hadoop_namenode_opts', '-XX:+UseParallelGC') %}
{% set gc_hadoop_datanode_opts = salt['pillar.get'](pod_config + ':gc_hadoop_datanode_opts', '-XX:+UseParallelGC') %}
{% set gc_hadoop_secondarynamenode_opts = salt['pillar.get'](pod_config + ':gc_hadoop_secondarynamenode_opts', '-XX:+UseParallelGC') %}
{% set yarn_nodemanager_opts = salt['pillar.get'](pod_config + ':yarn_nodemanager_opts', '-XX:+UseParallelGC') %}
{% set yarn_resourcemanager_opts = salt['pillar.get'](pod_config + ':yarn_resourcemanager_opts', '-XX:+UseParallelGC') %}
{% endif %}
# ==========================================================
{% set ha_nn1_rpc = ha_nn1 + '.' + domain + ':8020' %}
{% set ha_nn2_rpc = ha_nn2 + '.' + domain + ':8020' %}
{% set ha_nn1_http = ha_nn1 + '.' + domain + ':50070' %}
{% set ha_nn2_http = ha_nn2 + '.' + domain + ':50070' %}
{% set ha_nn1_https = ha_nn1 + '.' + domain + ':50470' %}
{% set ha_nn2_https = ha_nn2 + '.' + domain + ':50470' %}
{% set ha_fencing_ssh_key = '/data/hadoop/.ssh/id_rsa' %}
{% set qjm_sep = '.' + domain + ':8485;' %}
{% set qjm_uri = 'qjournal://' + qjm_nodes|join(qjm_sep) + '.' + domain + ':8485/' + client_short  %}
{% if ha_namenode %}
{% set hdfs_url = 'hdfs://' + client_short %}
{% else %}
{% set hdfs_url = 'hdfs://' + hmaster + ':9000' %}
{% endif %}
hadoop_config_test1:
  cmd.run:
    - name: echo "this is HA_NN1:"" {{ ha_nn1 }}"
hadoop_config_test2:
  cmd.run:
    - name: echo "this is HA_NN2:"" {{ ha_nn2 }}"
#-------------------------------------------------------------------------------
# hadoop dirs
#-------------------------------------------------------------------------------
hadoop_name_dir:
  file.directory:
    - name: {{ dfs_name_dir }}
    - user: {{ hadoop_user }}
    - group: {{ hadoop_group }}
    - mode: 755
    - makedirs: True
    - recurse: 
      - user
      - group
hadoop_data_dir:
  file.directory:
    - name: {{ dfs_data_dir }}
    - user: {{ hadoop_user }}
    - group: {{ hadoop_group }}
    - mode: 750
    - makedirs: True
    - recurse:
      - user
      - group
#hadoop_tmp_dir:
#  file.directory:
#    - name: {{ hadoop_data_dir }}/tmp
#    - user: {{ hadoop_user }}
#    - group: {{ hadoop_group }}
#    - mode: 777
#    - makedirs: True
#    - recurse:
#      - user
#      - group
hadoop_bin_dir:
  file.directory:
    - name: {{ bin_dir }}
    - user: {{ hadoop_user }}
    - group: {{ hadoop_group }}
    - mode: 775
    - makedirs: True
    - recurse:
      - user
      - group
#-------------------------------------------------------------------------------
# hadoop config files
#-------------------------------------------------------------------------------
{% if ha_namenode %} #{
hadoop_config_hadoop_core_site_ha:
  file.managed:
    - name: {{ hadoop_data_dir }}/config/core-site.xml
    - source: salt://hadoop/files/core-site-ha.jinja
    - user: {{ hadoop_user }}
    - group: {{ hadoop_group }}
    - template: jinja
    - defaults:
        hdfs_url: {{ hdfs_url }}
        zk_quorum: {{ zk_quorum }}
{% else %}
hadoop_config_hadoop_core_site:
  file.managed:
    - name: {{ hadoop_data_dir }}/config/core-site.xml
    - source: salt://hadoop/files/core-site.jinja
    - user: {{ hadoop_user }}
    - group: {{ hadoop_group }}
    - template: jinja
    - defaults:
        hdfs_url: {{ hdfs_url }}
{% endif %}
{% if ha_namenode %} #{
hadoop_config_hadoop_hdfs_site_ha:
  file.managed:
    - name: {{ hadoop_data_dir }}/config/hdfs-site.xml
    - source: salt://hadoop/files/hdfs-site-ha.jinja
    - user: {{ hadoop_user }}
    - group: {{ hadoop_group }}
    - template: jinja
    - defaults:
        dfs_replication_factor: {{ dfs_replication_factor }}
        namenode_address: {{ namenode_address }}
        datanode_address: {{ datanode_address }}
        datanode_write_timeout: {{ datanode_write_timeout }}
        client_short: {{ client_short }}
        ha_nn1: {{ ha_nn1 }}
        ha_nn2: {{ ha_nn2 }}
        ha_nn1_rpc: {{ ha_nn1_rpc }}
        ha_nn2_rpc: {{ ha_nn2_rpc }}
        ha_nn1_http: {{ ha_nn1_http }}
        ha_nn2_http: {{ ha_nn2_http }}
        ha_nn1_https: {{ ha_nn1_https }}
        ha_nn2_https: {{ ha_nn2_https }}
        qjm_uri: {{ qjm_uri }}
        ha_fencing_ssh_key: {{ ha_fencing_ssh_key }}
        dfs_name_dir: {{ dfs_name_dir }}
        dfs_data_dir: {{ dfs_data_dir }}
        dfs_journal_dir: {{ dfs_journal_dir }}
        zk_quorum: {{ zk_quorum }}
        cloud_provider: {{ cloud_provider }}
{% else %}
hadoop_config_hadoop_hdfs_site:
  file.managed:
    - name: {{ hadoop_data_dir }}/config/hdfs-site.xml
    - source: salt://hadoop/files/hdfs-site.jinja
    - user: {{ hadoop_user }}
    - group: {{ hadoop_group }}
    - template: jinja
    - defaults:
        dfs_replication_factor: {{ dfs_replication_factor }}
        namenode_address: {{ namenode_address }}
        datanode_address: {{ datanode_address }}
        datanode_write_timeout: {{ datanode_write_timeout }}
        cloud_provider: {{ cloud_provider }}
{% endif %} #}
hadoop_config_hadoop_mapred_site:
  file.managed:
    - name: {{ hadoop_data_dir }}/config/mapred-site.xml
    - source: salt://hadoop/files/mapred-site.jinja
    - user: {{ hadoop_user }}
    - group: {{ hadoop_group }}
    - template: jinja
    - defaults:
        job_tracker_address: {{ job_tracker_address }}
#hadoop_env:
#  file.append:
#    - name: {{ hadoop_data_dir }}/config/hadoop-env.sh
#    - text: |
#        #
#        # Prevent confirmation of remote host identity key
#        export HADOOP_SSH_OPTS="-o UserKnownHostsFile=/dev/null -o StrictHostKeyChecking=no"
hadoop_yarn_env:
  file.managed:
    - name: {{ hadoop_data_dir }}/config/yarn-env.sh
    - source: salt://hadoop_mem/files/yarn-env.jinja
    - user: {{ hadoop_user }}
    - group: {{ hadoop_group }}
    - mode:
    - template: jinja
    - defaults:
        yarn_heap_size: {{ yarn_heap_size }}
        yarn_resource_heap_size: {{ yarn_resource_heap_size }}
        yarn_timeline_heap_size: {{ yarn_timeline_heap_size }}
        yarn_node_heap_size: {{ yarn_node_heap_size }}
        yarn_nodemanager_opts: {{ yarn_nodemanager_opts }}
        yarn_resourcemanager_opts: {{ yarn_resourcemanager_opts }}
hadoop_env:
  file.managed:
    - name: {{ hadoop_data_dir }}/config/hadoop-env.sh
    - source: salt://hadoop_mem/files/hadoop-env.jinja
    - user: {{ hadoop_user }}
    - group: {{ hadoop_group }}
    - mode: 644
    - template: jinja
    - defaults:
        hadoop_heap_size: {{ hadoop_heap_size }}
        hadoop_namenode_init_heap_size: {{ hadoop_namenode_init_heap_size }}
        gc_hadoop_namenode_opts: {{ gc_hadoop_namenode_opts }}
        gc_hadoop_datanode_opts: {{ gc_hadoop_datanode_opts }}
        gc_hadoop_secondarynamenode_opts: {{ gc_hadoop_secondarynamenode_opts }}        
hadoop_config_slaves:
  file.managed:
    - name: {{ hadoop_data_dir }}/config/slaves
    - source: salt://hadoop/files/slaves.jinja
    - user: {{ hadoop_user }}
    - group: {{ hadoop_group }}
    - template: jinja
    - defaults:
        slaves_list: {{ slaves_list }}
        domain: {{ domain }}
hadoop_ssl_server:
  file.managed:
    - name: {{ hadoop_data_dir }}/config/ssl-server.xml
    - source: salt://hadoop/files/ssl-server.jinja
    - user: {{ hadoop_user }}
    - group: {{ hadoop_group }}
    - template: jinja
    - defaults:
        truststore_pw: {{ truststore_pw }}
        keystore_pw: {{ keystore_pw }}
hadoop_ssl_client:
  file.managed:
    - name: {{ hadoop_data_dir }}/config/ssl-client.xml
    - source: salt://hadoop/files/ssl-client.jinja
    - user: {{ hadoop_user }}
    - group: {{ hadoop_group }}
    - template: jinja
    - defaults:
        truststore_pw: {{ truststore_pw }}
        keystore_pw: {{ keystore_pw }}
hadoop_yarn:
  file.managed:
    - name: {{ hadoop_data_dir }}/config/yarn-site.xml
    - source: salt://hadoop/files/yarn-site.jinja
    - user: {{ hadoop_user }}
    - group: {{ hadoop_group }}
    - template: jinja
    - defaults:
        resource_manager: {{ hmaster }}
#-------------------------------------------------------------------------------
# SSL Certs
#-------------------------------------------------------------------------------
hadoop_install_certs:
  file.managed:
    - name: /data/hadoop/certs/keystore
    - source: salt://_a_binaries/certs/{{ security_apps_dir }}/tomcat/symphony_self_signed_wildcard.jks
    - user: {{ hadoop_user }}
    - group: {{ hadoop_group }}
    - dir_mode: 750
    - file_mode: 640
hadoop_install_truststore:
  file.managed:
    - name: /data/hadoop/certs/symphony_truststore
    - source: salt://_a_binaries/certs/{{ security_apps_dir }}/tomcat/tomcat.truststore
    - user: {{ hadoop_user }}
    - group: {{ hadoop_group }}
    - dir_mode: 750
    - file_mode: 640
#-------------------------------------------------------------------------------
# SSH keys
#-------------------------------------------------------------------------------
hadoop_ssh_dir:
  file.directory:
    - name: {{ hadoop_home_dir }}/.ssh
    - user: {{ hadoop_user }}
    - group: {{ hadoop_group }}
    - dir_mode: 700
    - makedirs: True
hadoop_pri_key:
  file.managed:
    - name: {{ hadoop_home_dir }}/.ssh/id_rsa
    - source: salt://_a_binaries/keys/{{ pod_name }}-hadoop-rsa
    - user: {{ hadoop_user }}
    - group: {{ hadoop_group }}
    - mode: 600
hadoop_pub_key:
  file.managed:
    - name: {{ hadoop_home_dir }}/.ssh/id_rsa.pub
    - source: salt://_a_binaries/keys/{{ pod_name }}-hadoop-rsa.pub
    - user: {{ hadoop_user }}
    - group: {{ hadoop_group }}
    - mode: 644
hadoop_authorized_keys_perm:
  file.managed:
    - name: {{ hadoop_home_dir }}/.ssh/authorized_keys
    - user: {{ hadoop_user }}
    - group: {{ hadoop_group }}
    - mode: 600
hadoop_authorized_keys:
  file.append:
    - name: {{ hadoop_home_dir }}/.ssh/authorized_keys
    - source: salt://_a_binaries/keys/{{ pod_name }}-hadoop-rsa.pub
hbase_ssh_dir:
  file.directory:
    - name: {{ hbase_home_dir }}/.ssh
    - user: {{ hbase_user }}
    - group: {{ hbase_group }}
    - dir_mode: 700
    - makedirs: True
hbase_pri_key:
  file.managed:
    - name: {{ hbase_home_dir }}/.ssh/id_rsa
    - source: salt://_a_binaries/keys/{{ pod_name }}-hbase-rsa
    - user: {{ hbase_user }}
    - group: {{ hbase_group }}
    - mode: 600
hbase_pub_key:
  file.managed:
    - name: {{ hbase_home_dir }}/.ssh/id_rsa.pub
    - source: salt://_a_binaries/keys/{{ pod_name }}-hbase-rsa.pub
    - user: {{ hbase_user }}
    - group: {{ hbase_group }}
    - mode: 644
hbase_authorized_keys_perm:
  file.managed:
    - name: {{ hbase_home_dir }}/.ssh/authorized_keys
    - user: {{ hbase_user }}
    - group: {{ hbase_group }}
    - mode: 600
hbase_authorized_keys:
  file.append:
    - name: {{ hbase_home_dir }}/.ssh/authorized_keys
    - source: salt://_a_binaries/keys/{{ pod_name }}-hbase-rsa.pub
#-------------------------------------------------------------------------------
# hadoop shell env
#-------------------------------------------------------------------------------
hadoop_bash_profile:
  file.managed:
    - name: {{ hadoop_home_dir }}/.bash_profile
    - source: salt://hadoop/files/bash_profile.jinja
    - user: {{ hadoop_user }}
    - group: {{ hadoop_group }}
    - template: jinja
    - defaults:
        hadoop_install_dir: {{ hadoop_install_dir }}
        hadoop_data_dir: {{ hadoop_data_dir }}
        hbase_install_dir: {{ hbase_install_dir }}
        java_home: {{ java_home }}
hadoop_bashrc:
  file.managed:
    - name: {{ hadoop_home_dir }}/.bashrc
    - source: salt://hadoop/files/bashrc.jinja
    - user: {{ hadoop_user }}
    - group: {{ hadoop_group }}
    - template: jinja
    - defaults:
        hadoop_install_dir: {{ hadoop_install_dir }}
        hadoop_data_dir: {{ hadoop_data_dir }}
        hbase_install_dir: {{ hbase_install_dir }}
        java_home: {{ java_home }}
hadoop_hbase_bash_profile:
  file.managed:
    - name: {{ hbase_home_dir }}/.bash_profile
    - source: salt://hadoop/files/bash_profile.jinja
    - user: {{ hbase_user }}
    - group: {{ hbase_group }}
    - template: jinja
    - defaults:
        hadoop_install_dir: {{ hadoop_install_dir }}
        hadoop_data_dir: {{ hadoop_data_dir }}
        hbase_install_dir: {{ hbase_install_dir }}
        java_home: {{ java_home }}
hadoop_hbase_bashrc:
  file.managed:
    - name: {{ hbase_home_dir }}/.bashrc
    - source: salt://hadoop/files/bashrc.jinja
    - user: {{ hbase_user }}
    - group: {{ hbase_group }}
    - template: jinja
    - defaults:
        hadoop_install_dir: {{ hadoop_install_dir }}
        hadoop_data_dir: {{ hadoop_data_dir }}
        hbase_install_dir: {{ hbase_install_dir }}
        java_home: {{ java_home }}
#-------------------------------------------------------------------------------
# Install Jolokia agent for Hadoop
#-------------------------------------------------------------------------------
{% if hadoop.enable == True %}
hadoop_jolokia_agent_install:
  pkg.installed:
    - name: jolokia_agent
    - fromrepo: symphony_es_monitoring_tools
hadoop_jolokia_agent_perms:
  file.managed:
    - name: {{ jolokia_jar }}
    - mode: 644
{% endif %}
{% if not ha_namenode and (stype == 'hmaster' or 'hmaster' in stype) %}
#-------------------------------------------------------------------------------
# Non-HA NameNode Format
#-------------------------------------------------------------------------------
hadoop_namenode_format:
  cmd.run:
    - name: {{ hadoop_install_dir }}/bin/hdfs namenode -format
    - runas: {{ hadoop_user }}
    - unless: test -d {{ dfs_name_dir }}/current
{% endif %}
{% if allinone_ha %}
#-------------------------------------------------------------------------------
# Multi-Node Cluster does not use systemd/systemctl
#-------------------------------------------------------------------------------
hadoop_disable:
  service.dead:
    - name: hadoop
    - enable: False
{% endif %}
