{% from 'common/env_vars.sls' import env,stype %}
{% from 'hbase/replication/inc.sls' import  hbase_shell,hbase_bin_dir,hbase_user  %}


{% if stype == 'hmaster' or 'hmaster' in stype %}

hbase_replication_enable_table_replication:
   cmd.run:
     - name: {{ hbase_shell }} {{ hbase_bin_dir }}/enable_table_replication.rb
     - runas: {{ hbase_user }}

{% endif %}
