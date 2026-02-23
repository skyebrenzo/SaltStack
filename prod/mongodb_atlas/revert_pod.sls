################################################################################
# Revert a Pod to use Symphony's managed MongoDB.
#-------------------------------------------------------------------------------
# Description:
#   This Salt state can be used to revert a migration of a Pod that was migrated
# to use MongoDB Atlas.
################################################################################

{% from 'common/env_vars.sls' import hostname,stype_list %}
{% from 'mongodb_atlas/config.sls' import mongodb_atlas_active %}


{% if mongodb_atlas_active == False %}

{% set is_zk = 'zookeeper' in stype_list %}
{% set is_mongo = 'mongo' in stype_list %}

# Only one Zookeeper minion needs to be elected to execute a zk.reload state runner.
{% set is_zk_boot = salt['grains.get']('zk_boot', False) %}

include:
  - mongodb_atlas.stop_pod
  - mongodb_atlas.uninstall

{% if is_zk == true %}
  - zk.config_gen2
{% if is_zk_boot == True %}
  - zk.reload
{% endif %} # ends "is is_zk_boot == True"
{% endif %} # ends "if is_zk == true"

{% if is_mongo == true %}
  - mongo
{% endif %} # ends "if is_mongo == true"

  - mongodb_atlas.start_pod

{% endif %} # ends "if mongodb_atlas_active == True"
