# List all replication peer clusters.
# hbase> list_peers

{% from 'common/env_vars.sls' import env,stype %}
{% from 'hadoop/inc.sls' import hbase_user,hbase_group,hbase_install_dir  %}
{% from 'hbase/replication/inc.sls' import hbase_replication_script,hbase_user,hbase_bin_dir,hbase_shell %}


{% if stype == 'hmaster' or 'hmaster' in stype %}


hbase_replication_list_peers:
   cmd.run:
     - name: echo "list_peers" | {{ hbase_shell }} | egrep 'ENABLED|DISABLED'
     - runas: {{ hbase_user }}

{% endif %}
