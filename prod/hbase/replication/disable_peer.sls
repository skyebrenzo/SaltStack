# Stops the replication stream to the specified cluster, but still
# keeps track of new edits to replicate
# hbase> disable_peer ‘1’

{% from 'common/env_vars.sls' import env,stype %}
{% from 'hbase/replication/inc.sls' import  hbase_replication_peer_zk_quorum,hbase_replication_peer_id,hbase_user,hbase_shell %}


{% if stype == 'hmaster' or 'hmaster' in stype %}


hbase_replication_diable_peer:
   cmd.run:
     - name: echo "disable_peer '{{ hbase_replication_peer_id }}'" | {{ hbase_shell }}
     - runas: {{ hbase_user }}

{% endif %}
