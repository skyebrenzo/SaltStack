# Stops the specified replication stream and deletes all the meta
# information kept about it.  hbase> remove_peer ‘1’

{% from 'common/env_vars.sls' import env,stype %}
{% from 'hbase/replication/inc.sls' import hbase_replication_peer_id,hbase_user,hbase_shell %}



{% if stype == 'hmaster' or 'hmaster' in stype %}


hbase_replication_remove_peer:
   cmd.run:
     - name: echo "remove_peer '{{ hbase_replication_peer_id }}'" | {{ hbase_shell }}
     - runas: {{ hbase_user }}

{% endif %}
