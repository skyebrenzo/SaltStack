{#
 # Description:
 #    - this state checks if a restart of this instance will cause a Hadoop/HBase outage
 #
 # Run as:
 #
 #    salt $MINION state.apply hadoop.check_outage_on_restart saltenv=$ENV
 #
 # Look for any output like:
 #
 #    WARNING: restart of this instance will likely cause a Hadoop/HBase outage
 #}

{% from 'common/env_vars.sls' import stype %}
{% from 'hadoop/inc.sls' import ha_namenode %}


{% if stype == 'hmaster' or 'hmaster' in stype %}

check_stype_hmaster:
  cmd.run:
    - name: echo "this instance is a hmaster"

{% if ha_namenode %}
#-------------------------------------------------------------------------------
# stype is hmaster / POD has HA NameNode: instance restart will not cause outage
#-------------------------------------------------------------------------------
check_ha_namenode:
  cmd.run:
    - name: echo "this POD is configured for HA NameNode"

check_ha_namenode_restart_no_outage:
  cmd.run:
    - name: echo "restart of this instance should NOT cause a Hadoop/HBase outage"

check_restart_fyi_1:
  cmd.run:
    - name: echo "remember to use pod.stop_node"

{% else %}

#-------------------------------------------------------------------------------
# stype is hmaster / POD has Non-HA NameNode: instance restart will cause outage
#-------------------------------------------------------------------------------
check_ha_namenode:
  cmd.run:
    - name: echo "this POD is NOT configured for HA NameNode"

check_ha_namenode_restart_outage:
  cmd.run:
    - name: echo "WARNING:"" restart of this instance will likely cause a Hadoop/HBase outage"

{% endif %}

{% else %}

check_stype_non_hmaster:
  cmd.run:
    - name: echo "this instance is NOT a hmaster"

check_restart_no_outage:
  cmd.run:
    - name: echo "restart of this instance should NOT cause a Hadoop/HBase outage"

check_restart_fyi_2:
  cmd.run:
    - name: echo "remember to use pod.stop_node"

{% endif %}

