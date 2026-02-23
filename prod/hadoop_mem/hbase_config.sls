{% from 'common/env_vars.sls' import client_short,env,stype,os,hostname,domain,allinone,allinone_ha,
                                     pod_defaults,pod_config,zk_quorum,pod_name,
                                     default_user,default_group,java %}

{% from 'hadoop/inc.sls'                                import hadoop_install_dir,hbase_install_dir,hbase_replication_enabled %}
{% from 'common/jolokia.sls'                            import jolokia_jar,hbase_master, hbase_region_server -%}
{% from 'infra/security/assets/inc.sls'                 import security_apps_dir %}
{% from 'infra/security/assets/services/tomcat/inc.sls' import truststore_pw, keystore_pw %}
{% set java_home = '/usr/lib/jvm/java' %}
{% set hbase_user = 'hbase' %}
{% set hbase_group = 'hbase' %}
{% set default_hmaster = client_short + '-hbase-master' %}
{% set hmaster = salt['grains.get']('hmaster', default_hmaster) + '.symphony.com' %}
{% set hbase_node_hostname = hostname + "." + domain %}
{% set hbase_dir = '/opt/hbase' %}
{% set hadoop_data_dir = '/data/hadoop' %}
{% set hbase_data_dir = '/data/hbase' %}
{% set bin_dir = '/data/bin' %}
{% set hbase_home_dir = '/data/hbase' %}
{% set hbase_rootdir = 'hdfs://' + hmaster + ':9000/hbase' %}
{% set ha_namenode = salt['pillar.get'](pod_config + ':ha_namenode', False) %}
{% if ha_namenode %}
{% set hbase_rootdir = 'hdfs://' + client_short + '/hbase' %}
{% else %}
{% set hbase_rootdir = 'hdfs://' + hmaster + ':9000/hbase' %}
{% endif %}
{% set hbase_debug = salt['grains.get']('hbase_debug', False) %}
{% set hbase_boot = salt['grains.get']('hbase_boot', False) %}
{% set slaves_list = salt['grains.get']('hslaves', '') %}
{% set topology = salt['pillar.get'](pod_config + ':topology') %}
# ==========================================================
#set GC variables for non ca_1x1 and ca_1x3 pods
{% set hbase_heap_size = salt['pillar.get'](pod_config + ':hbase_heap_size', '1500') %}
{% set hbase_regionserver_jvm_opt = salt['pillar.get'](pod_config + ':hbase_regionserver_jvm_opt', '') %}
{% set hbase_regionserver_jvm_opt = hbase_regionserver_jvm_opt if hbase_regionserver_jvm_opt != None else '' %}
{% set hbase_master_jvm_opt = salt['pillar.get'](pod_config + ':hbase_master_jvm_opt', ' ') %}
{% set hbase_master_jvm_opt = hbase_master_jvm_opt if hbase_master_jvm_opt != None else '' %}
#set GC variables for 1m, ca1x1 and allinone pods
{% if topology in ['ca_1x1','1m','allinone'] %}
{% set hbase_heap_size = salt['pillar.get'](pod_config + ':hbase_heap_size', '5000') %}
{% set hbase_regionserver_jvm_opt = salt['pillar.get'](pod_config + ':hbase_regionserver_jvm_opt', '-Xmx4g -Xms4g -XX:MaxGCPauseMillis=500 -XX:+UseG1GC') %}
{% set hbase_master_jvm_opt = salt['pillar.get'](pod_config + ':hbase_master_jvm_opt', '-Xmx750m -Xms750m -XX:+UseParallelGC') %}
{% endif %}
 #set GC variables for 3m, ca1x3
{% if topology in ['ca_1x3','3m'] %}
{% set hbase_heap_size = salt['pillar.get'](pod_config + ':hbase_heap_size', '5000') %}
{% set hbase_regionserver_jvm_opt = salt['pillar.get'](pod_config + ':hbase_regionserver_jvm_opt', '-Xmx4g -Xms4g -XX:MaxGCPauseMillis=500 -XX:+UseG1GC') %}
{% set hbase_master_jvm_opt = salt['pillar.get'](pod_config + ':hbase_master_jvm_opt', '-Xmx750m -Xms750m -XX:+UseParallelGC') %}
{% endif %}
# ==========================================================
# Certs & Keystores
# ==========================================================
include:
  - infra.security.assets.inc
#-------------------------------------------------------------------------------
# configure bash_profile
#-------------------------------------------------------------------------------
hbase_bash_profile:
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
#-------------------------------------------------------------------------------
# configure bashrc
#-------------------------------------------------------------------------------
hbase_bashrc:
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
# hbase config files
#-------------------------------------------------------------------------------
hbase_config_dir:
  file.directory:
    - name: {{ hbase_data_dir }}/config
    - user: {{ hbase_user }}
    - group: {{ hbase_group }}
    - mode: 755
    - recurse:
      - user
      - group
hbase_env:
  file.managed:
    - name: {{ hbase_data_dir }}/config/hbase-env.sh
    - source: salt://hadoop_mem/files/hbase-env.jinja
    - user: {{ hbase_user }}
    - group: {{ hbase_group }}
    - mode: 644
    - template: jinja
    - defaults:
        hbase_data_dir: {{ hbase_data_dir }}
        hbase_debug: {{ hbase_debug }}
        hbase_heap_size: {{ hbase_heap_size }}
        hbase_regionserver_jvm_opt: {{ hbase_regionserver_jvm_opt }} 
        hbase_master_jvm_opt: {{ hbase_master_jvm_opt }} 
        java_home: {{ java_home }}
        truststore_pw: {{ truststore_pw }}
hbase:
  file.managed:
    - name: {{ hbase_dir }}/bin/hbase
    - source: salt://hadoop_mem/files/hbase.jinja
    - user: {{ hbase_user }}
    - group: {{ hbase_group }}
    - template: jinja
    - defaults:
        hbase_data_dir: {{ hbase_data_dir }}
        java_home: {{ java_home }}
hbase_site:
  file.managed:
    - name: {{ hbase_data_dir }}/config/hbase-site.xml
    - source: salt://hadoop/files/hbase-site.jinja
    - user: {{ hbase_user }}
    - group: {{ hbase_group }}
    - template: jinja
    - defaults:
        hbase_rootdir: {{ hbase_rootdir }}
        zk_quorum: {{ zk_quorum }}
        keystore_pw: {{ keystore_pw }}
        hbase_replication_enabled: {{ hbase_replication_enabled }}
        hbase_node_hostname: {{ hbase_node_hostname }}
hbase_regionservers:
  file.managed:
    - name: {{ hbase_data_dir }}/config/regionservers
    - source: salt://hadoop/files/regionservers.jinja
    - user: {{ hbase_user }}
    - group: {{ hbase_group }}
    - template: jinja
    - defaults:
        slaves_list: {{ slaves_list }}
        domain: {{ domain }}
{% if ha_namenode %}
hbase_start_hbase_ha_sh:
  file.managed:
    - name: {{ hbase_dir }}/bin/start-hbase.sh
    - source: salt://hadoop/files/start-hbase-ha.sh
    - user: {{ hbase_user }}
    - group: {{ hbase_group }}
    - mode: 755
{% endif %}
hbase_libs_to_hdfs_sh:
  file.managed:
    - name: {{ bin_dir }}/hbase_jars_to_hdfs.sh
    - source: salt://hadoop/files/hbase_jars_to_hdfs.sh
    - user: {{ hbase_user }}
    - group: {{ hbase_group }}
    - mode: 755
hbase_backup_sh:
  file.managed:
    - name: {{ bin_dir }}/hbase_backup.sh
    - source: salt://hadoop/files/hbase_backup.sh
    - user: {{ hbase_user }}
    - group: {{ hbase_group }}
    - mode: 755
# this can make salt commands hang: we need a max_retries limit
#
#hbase_available:
#  cmd.run:
#    - name: while test 0 -eq $(netstat -ntl | grep 9000 | wc -l); do sleep 1; done
{% if hbase_boot %}
hbase_make_hbase_dir:
  cmd.run:
    - name: {{ hadoop_install_dir }}/bin/hdfs dfs -mkdir -p /hbase
    - runas: hadoop
    - onlyif: {{ hadoop_install_dir }}/bin/hdfs dfs -ls -d / > /dev/null 2>&1
hbase_chown_hbase_dir:
  cmd.run:
    - name: {{ hadoop_install_dir }}/bin/hdfs dfs -chown hbase:hbase /hbase
    - runas: hadoop
    - onlyif: {{ hadoop_install_dir }}/bin/hdfs dfs -ls -d / > /dev/null 2>&1
hbase_make_hdfs_backups_dir:
  cmd.run:
    - name: {{ hadoop_install_dir }}/bin/hdfs dfs -mkdir -p /backups
    - runas: hadoop
    - onlyif: {{ hadoop_install_dir }}/bin/hdfs dfs -ls -d / > /dev/null 2>&1
hbase_chmod_hdfs_backups_dir:
  cmd.run:
    - name: {{ hadoop_install_dir }}/bin/hdfs dfs -chmod 777 /backups
    - runas: hadoop
    - onlyif: {{ hadoop_install_dir }}/bin/hdfs dfs -ls -d / > /dev/null 2>&1
hbase_make_local_backups_dir:
  file.directory:
    - name: /data/backups
    - user: {{ default_user }}
    - group: {{ default_group }}
    - dir_mode: 777
    - recurse:
      - user
      - group
hbase_make_local_hbase_backups_dir:
  file.directory:
    - name: /data/backups/hbase
    - user: {{ hbase_user }}
    - group: {{ hbase_group }}
    - dir_mode: 750
    - file_mode: 640
    - recurse:
        - user
        - group
        - mode
hbase_install_libs_to_hdfs:
  cmd.run:
    - name: cd {{ bin_dir }}; ./hbase_jars_to_hdfs.sh
    - cwd: {{ bin_dir }}
    - runas: hadoop
    - onlyif: {{ hadoop_install_dir }}/bin/hdfs dfs -ls -d / > /dev/null 2>&1
{% endif %}
{% if allinone_ha %}
#-------------------------------------------------------------------------------
# Multi-Node Cluster does not use systemd/systemctl
#-------------------------------------------------------------------------------
hbase_disable:
  service.dead:
    - name: hbase
    - enable: False
{% else %}
#-------------------------------------------------------------------------------
# All-in-One (1M) use a better start/stop script than default one from RPM
#-------------------------------------------------------------------------------
hbase_symphony_start_sh:
  file.managed:
    - name: /opt/hbase/bin/symphony-hbase-start.sh
    - source: salt://hadoop/files/symphony-hbase-start.jinja
    - user: {{ hbase_user }}
    - group: {{ hbase_group }}
    - mode: 755
hbase_symphony_stop_sh:
  file.managed:
    - name: /opt/hbase/bin/symphony-hbase-stop.sh
    - source: salt://hadoop/files/symphony-hbase-stop.jinja
    - user: {{ hbase_user }}
    - group: {{ hbase_group }}
    - mode: 755
{% endif %}
#-------------------------------------------------------------------------------
# SSL Certs
#-------------------------------------------------------------------------------
hbase_install_certs:
  file.managed:
    - name: /data/hbase/certs/keystore
    - source: salt://_a_binaries/certs/{{ security_apps_dir }}/tomcat/symphony_self_signed_wildcard.jks
    - user: {{ hbase_user }}
    - group: {{ hbase_group }}
    - dir_mode: 750
    - file_mode: 640
hbase_install_truststore:
  file.managed:
    - name: /data/hbase/certs/symphony_truststore
    - source: salt://_a_binaries/certs/{{ security_apps_dir }}/tomcat/tomcat.truststore
    - user: {{ hbase_user }}
    - group: {{ hbase_group }}
    - dir_mode: 750
    - file_mode: 640
hbase_config_add_hadoop_group:
  group.present:
    - name: hadoop
    - addusers:
      - hbase
#-------------------------------------------------------------------------------
# Install Jolokia agent for Hbase
#-------------------------------------------------------------------------------
{% if hbase_master.enable == True %}
hbase_jolokia_agent_install:
  pkg.installed:
    - name: jolokia_agent
    - fromrepo: symphony_es_monitoring_tools
hbase_jolokia_agent_perms:
  file.managed:
    - name: {{ jolokia_jar }}
    - mode: 644
{% endif %}
