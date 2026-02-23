{% from 'common/env_vars.sls' import allinone,pod_config,pod_defaults %}

{% set hbase_replication_enabled = salt['pillar.get'](pod_defaults + ':hbase_replication_enabled', False) %}
{% set hbase_replication_enabled = salt['pillar.get'](pod_config   + ':hbase_replication_enabled', hbase_replication_enabled) %}

{% set hadoop_user = 'hadoop' %}
{% set hadoop_group = 'hadoop' %}
{% set hbase_user = 'hbase' %}
{% set hbase_group = 'hbase' %}

{% if allinone %}
{% set hadoop_install_dir = '/opt/hadoop' %}
{% set hadoop_data_dir = '/data/hadoop' %}
{% set hadoop_home_dir = '/data/hadoop' %}
{% set hbase_install_dir = '/opt/hbase' %}
{% set hbase_data_dir = '/data/hbase' %}
{% set hbase_bin_dir = hbase_data_dir + '/bin' %}
{% set hbase_home_dir = '/data/hbase' %}
{% set hadoop_user = 'hadoop' %}
{% set hadoop_group = 'hadoop' %}
{% set hbase_user = 'hbase' %}
{% set hbase_group = 'hbase' %}
{% else %}
{% set hadoop_install_dir = '/data/hadoop' %}
{% set hadoop_data_dir = '/data/hadoop' %}
{% set hadoop_home_dir = '/data/hadoop' %}
{% set hbase_install_dir = '/data/hbase' %}
{% set hbase_data_dir = '/data/hbase' %}
{% set hbase_bin_dir = hbase_data_dir + '/bin' %}
{% set hbase_home_dir = '/data/hbase' %}
{% set hadoop_user = 'centos' %}
{% set hadoop_group = 'centos' %}
{% set hbase_user = 'centos' %}
{% set hbase_group = 'centos' %}
{% endif %}

{% set ha_namenode = salt['pillar.get'](pod_config + ':ha_namenode', False) %}

{% set ha_nn1 = salt['grains.get']('ha_nn1') %}
{% if ha_nn1 is not defined or ha_nn1 == '' %}
{% set ha_nn1 = salt['pillar.get'](pod_config + ':ha_nn1') %}
{% endif %}

{% set ha_nn2 = salt['grains.get']('ha_nn2') %}
{% if ha_nn2 is not defined or ha_nn2 == '' %}
{% set ha_nn2 = salt['pillar.get'](pod_config + ':ha_nn2') %}
{% endif %}

{% set qjm_nodes = salt['grains.get']('qjm_nodes', '') %}
{% if qjm_nodes is not defined or qjm_nodes == '' %}
{% set qjm_nodes = salt['pillar.get'](pod_config + ':qjm_nodes') %}
{% endif %}

