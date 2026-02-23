################################################################################
# Reload a Pod configuration using MongoDB Atlas
#-------------------------------------------------------------------------------
# Description:
#   This Salt state can be used to apply the necessary MongoDB Atlas
# configurations to a Pod.
#
# Attention:
#   - This script will stop MongoDB
################################################################################

{% from 'common/env_vars.sls' import hostname,stype_list,zk_list %}
{% from 'mongodb_atlas/config.sls' import mongodb_atlas_active,mongodb_atlas_client_minion %}

{% if mongodb_atlas_active == True %}

{% set is_mongo = 'mongo' in stype_list %}
{% set is_client_minion = hostname == mongodb_atlas_client_minion %}
{% set is_zk = 'zookeeper' in stype_list %}

# Only one Zookeeper minion needs to be elected to execute a zk.reload state runner.
{% set is_zk_boot = salt['grains.get']('zk_boot', False) %}

include:
  - mongodb_atlas.nop
{% if is_mongo == true %}
  - mongo.stop
{% endif %} # ends "if is_mongo == true"
{% if is_client_minion == true %}
  - mongodb_atlas.install
{% endif %} # ends "if is_client_minion == true"

{% if is_zk == true %}
  - zk.config_gen2
{% if is_zk_boot == True %}
  - zk.reload
{% endif %} # ends "if is_zk_boot == True"
{% endif %} # ends "if is_zk == true"

{% endif %} # ends "if mongodb_atlas_active == True"
