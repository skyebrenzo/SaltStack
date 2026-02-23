# Restarts the replication to the specified peer cluster,
# continuing from where it was disabled.
# hbase> enable_peer ‘1’

{% from 'common/env_vars.sls' import env,stype %}
{% from 'hbase/replication/inc.sls' import hbase_replication_peer_id,hbase_user,hbase_shell %}


{% if stype == 'hmaster' or 'hmaster' in stype %}


hbase_replication_enable_peer:
   cmd.run:
     - name: echo "enable_peer '{{ hbase_replication_peer_id }}'" | {{ hbase_shell }}
     - runas: {{ hbase_user }}

{% endif %}
