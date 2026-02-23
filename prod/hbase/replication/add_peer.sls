# Add a peer cluster to replicate to, the id must be a short and
# the cluster key is composed like this:
# hbase> add_peer ‘1’, “server1.cie.com:2181:/hbase”

{% from 'common/env_vars.sls' import env,stype %}
{% from 'hbase/replication/inc.sls' import  hbase_replication_peer_zk_quorum,hbase_replication_peer_id,hbase_user,hbase_shell,hbase_bin_dir %}


{% if stype == 'hmaster' or 'hmaster' in stype %}

hbase_replication_add_peer:
   cmd.run:
     - name: {{ hbase_shell }} {{ hbase_bin_dir }}/add_peer.rb '{{ hbase_replication_peer_id }}' '{{ hbase_replication_peer_zk_quorum }}'
     - runas: {{ hbase_user }}


{% endif %}
