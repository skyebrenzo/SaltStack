{% from 'common/env_vars.sls' import pod_config %}
{% from 'hadoop/inc.sls' import hbase_user,hbase_group,hbase_install_dir,hbase_bin_dir,hbase_data_dir  %}

{% set hbase_user = hbase_user %}
{% set hbase_group = hbase_group %}
{% set hbase_install_dir = hbase_install_dir %}
{% set hbase_bin_dir  = hbase_bin_dir %}
{% set hbase_data_dir = hbase_data_dir %}
{% set hbase_log_dir = hbase_data_dir + '/logs' %}

{% set hbase_replication_peer_zk_quorum = salt['pillar.get'](pod_config + ':hbase_replication_peer_zk_quorum') %}
{% set hbase_replication_peer_hdfs_name_node = salt['pillar.get'](pod_config + ':hbase_replication_peer_hdfs_name_node') %}
{% set hbase_replication_peer_id = '1' %}

{% set hbase_shell = hbase_install_dir + '/bin/hbase shell --noninteractive' %}

{% set snapshot_suffix = 'SaltHbaseReplicationSnap' %}

{% set hbase_scan_cached_rows = '10000' %}
{% set hbase_export_snapshot_verify_checksum = 'true' %}

#--------------------------------------
# deprecated below this line
#--------------------------------------
{% set hbase_copy_tables_list = hbase_bin_dir + '/copy_tables_list.txt' %}
{% set hbase_verify_replication_list = hbase_install_dir + '/bin/verify_replication_list.txt' %}




