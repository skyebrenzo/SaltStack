{% from 'common/env_vars.sls' import env,stype %}
{% from 'hbase/replication/inc.sls' import  hbase_shell,hbase_bin_dir,hbase_user,hbase_copy_tables_list,hbase_import_snapshot_list  %}

{% if stype == 'hmaster' or 'hmaster' in stype %}
{% set tstamp = salt["cmd.run"]("date +%Y.%M.%d_%H:%M:%S") %}

hbase_replication_generate_copy_tables_list:
   cmd.run:
     - name: {{ hbase_shell }} {{ hbase_bin_dir }}/copy_tables.rb

hbase_replication_copy_tables_list:
   cmd.run:
     - name: parallel < {{ hbase_copy_tables_list }}
     - runas: {{ hbase_user }}
     - use_vt: True

hbase_replication_archive_snapshot_list:
   cmd.run:
     - name: mv {{ hbase_copy_tables_list }} {{ hbase_copy_tables_list }}.{{ tstamp }}
     - runas: {{ hbase_user }}
     - use_vt: True

{% endif %}