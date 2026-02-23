{% from 'hbase/replication/inc.sls' import hbase_user,hbase_shell %}

{% set hbase_boot = salt['grains.get']('hbase_boot', False) %}

{% if hbase_boot == True %}

hbase_replication_drop_tables_current_hbase_txt:
  file.absent:
    - name:  /data/utils/sbe/current_hbase.txt

hbase_replication_drop_tables_all:
  cmd.run:
    - name: echo 'list.each {|t| disable t; drop t}' | {{ hbase_shell }}
    - runas: {{ hbase_user }}

{% endif %}
