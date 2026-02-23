# WARNING: start/stop replication is only meant to be used in critical load situations.
# Restarts all the replication features. The state in which each stream starts in is undetermined.
# hbase> start_replication
#
{% from 'common/env_vars.sls' import env,stype %}
{% from 'hbase/replication/inc.sls' import hbase_replication_peer_id,hbase_user,hbase_shell  %}

{% if stype == 'hmaster' or 'hmaster' in stype %}


hbase_replication_start_emergency_only:
   cmd.run:
     - name: echo "start_replication '{{ hbase_replication_peer_id }}'" | {{ hbase_shell }}
     - runas: {{ hbase_user }}

{% endif %}
