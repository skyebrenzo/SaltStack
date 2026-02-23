{% from 'common/env_vars.sls' import env,stype %}
{% from 'hbase/replication/inc.sls' import  hbase_shell,hbase_bin_dir,hbase_user,hbase_verify_replication_list,hbase_import_snapshot_list  %}

{% if stype == 'hmaster' or 'hmaster' in stype %}
{% set tstamp = salt["cmd.run"]("date +%Y.%M.%d_%H:%M:%S") %}

hbase_replication_generate_verify_replication_list:
   cmd.run:
     - name: {{ hbase_shell }} {{ hbase_bin_dir }}/verify_replication.rb

hbase_replication_verify_replication_list:
   cmd.run:
     - name: parallel < {{ hbase_verify_replication_list }}
     - runas: {{ hbase_user }}
     - use_vt: True

hbase_replication_archive_snapshot_list:
   cmd.run:
     - name: mv {{ hbase_verify_replication_list }} {{ hbase_verify_replication_list }}.{{ tstamp }}
     - runas: {{ hbase_user }}
     - use_vt: True

{% endif %}