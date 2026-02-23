{% from 'common/env_vars.sls' import env,stype %}
{% from 'hbase/replication/inc.sls' import  hbase_shell,hbase_user,hbase_bin_dir,snapshot_suffix  %}


{% if stype == 'hmaster' or 'hmaster' in stype %}

hbase_replication_delete_snapshots:
   cmd.run:
     - name: {{ hbase_shell }} {{ hbase_bin_dir }}/delete_snapshots.rb {{ snapshot_suffix }}
     - runas: {{ hbase_user }}

{% endif %}
