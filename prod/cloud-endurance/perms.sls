# This state will fix the permission associated with the /data/directory,
#        for all the below services permissions are taken care by the rpm's.


## Hadoop and hbase permissions
{% from 'hadoop/inc.sls' import hadoop_user,hadoop_group,hbase_user,hbase_group,
                                hadoop_data_dir,hbase_data_dir,
                                hadoop_home_dir,hbase_home_dir %}

ce_perms_hadoop_data:
  file.directory:
    - name: {{ hadoop_data_dir }}
    - user: {{ hadoop_user }}
    - group: {{ hadoop_group }}
    - file_mode: 640
    - dir_mode: 750
    - recurse:
      - user
      - group
      - mode

ce_perms_hadoop_dfs_data:
  file.directory:
    - name: /data/dfs
    - user: {{ hadoop_user }}
    - group: {{ hadoop_group }}
    - file_mode: 640
    - dir_mode: 750
    - recurse:
      - user
      - group
      - mode

ce_perms_hbase_data:
  file.directory:
    - name: {{ hbase_data_dir }}
    - user: {{ hbase_user }}
    - group: {{ hbase_group }}
    - file_mode: 640
    - dir_mode: 750
    - recurse:
      - user
      - group
      - mode

## Solr permissions

{% set solr_user = 'solr' %}
{% set solr_group = 'solr' %}
{% set solr_data_dir = '/data/solr' %}

ce_perms_solr_data:
  file.directory:
    - name: {{ solr_data_dir }}
    - user: {{ solr_user }}
    - group: {{ solr_group }}
    - file_mode: 640
    - dir_mode: 750
    - recurse:
      - user
      - group
      - mode

## Elasticsearch permissions

{% set es_user = 'elasticsearch' %}
{% set es_group = 'elasticsearch' %}
{% set es_data_dir = '/data/elasticsearch' %}

ce_perms_es_data:
  file.directory:
    - name: {{ es_data_dir }}
    - user: {{ es_user }}
    - group: {{ es_group }}
    - file_mode: 640
    - dir_mode: 750
    - recurse:
      - user
      - group
      - mode

## Nginx permissions

{% set nginx_user = 'nginx' %}
{% set nginx_group = 'nginx' %}
{% set nginx_data_dir = '/data/nginx' %}

ce_perms_nginx_data:
  file.directory:
    - name: {{ nginx_data_dir }}
    - user: {{ nginx_user }}
    - group: {{ nginx_group }}
    - file_mode: 640
    - dir_mode: 750
    - recurse:
      - user
      - group
      - mode

## Mongo permission patch

{% set mongo_user = 'mongod' %}
{% set mongo_group = 'mongod' %}
{% set mongo_log_dir = '/data/logs' %}

ce_perms_mongod_log:
  file.directory:
    - name: {{ mongo_log_dir }}
    - user: {{ mongo_user }}
    - group: {{ mongo_group }}
    - file_mode: 640
    - dir_mode: 750
    - recurse:
      - user
      - group
      - mode

## Telegraf permission patch
{% from 'monitor/client/telegraf/init.sls' import enable_telegraf %}
{% if enable_telegraf  %}
{% set telegraf_user = 'telegraf' %}
{% set telegraf_group = 'telegraf' %}
{% set telegraf_data_dir = '/data/telegraf' %}

ce_perms_telegraf_data:
  file.directory:
    - name: {{ telegraf_data_dir }}
    - user: {{ telegraf_user }}
    - group: {{ telegraf_group }}
    - file_mode: 640
    - dir_mode: 750
    - recurse:
      - user
      - group
      - mode

{% endif %}

## Misc permission patch

ce_perms_bin_data:
  file.directory:
    - name: /data/bin
    - user: centos
    - group: centos
    - file_mode: 640
    - dir_mode: 750
    - recurse:
      - user
      - group
      - mode

ce_perms_certs_data:
  file.directory:
    - name: /data/certs
    - user: centos
    - group: centos
    - file_mode: 640
    - dir_mode: 750
    - recurse:
      - user
      - group
      - mode

ce_perms_sftp_retention_sub_files:
  file.directory:
    - name: /data/sftp/retention
    - user: tomcat
    - group: sftponly
    - file_mode: 640
    - dir_mode: 750
    - recurse:
      - user
      - group
      - mode

ce_perms_sftp_retention_dir_self:
  file.directory:
    - name: /data/sftp/retention
    - user: SymphonyRetentionAPP
    - group: sftponly
    - dir_mode: 2770