# ===========================================================================================
# Purpose:
# clear all data in hbase
# ===========================================================================================
{% from 'common/env_vars.sls' import env,stype,os,hostname,domain,user,group with context %}
{% from 'hadoop/inc.sls' import hbase_install_dir %}

{% set hbase_boot = salt['grains.get']('hbase_boot', False) %}

{% set hbase_data_dir = '/data/hbase' %}
{% set hbase_user = 'hbase' %}
{% set hbase_group = 'hbase' %}

{% set hbase_exe = '/opt/hbase/bin/hbase' %}


{% if hbase_boot == True %} #{

# ===========================================================================================
# delete the file that contains the hbase data 'version'
# the data 'version' drives which hbase 'schema migration' scripts are run
# ===========================================================================================
hbase_data_version_file_delete:
  cmd.run:
    - name: rm -f /data/utils/sbe/current_hbase.txt

# ===========================================================================================
# delete all the tables in hbase
# ===========================================================================================
hbase_data_wipe:
  cmd.run:
    - name: echo 'list.each {|t| disable t; drop t}; quit;' | {{ hbase_exe }} shell
    - runas: {{ hbase_user }}

{% endif %} #}
