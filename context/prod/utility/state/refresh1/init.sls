{% from 'common/env_vars.sls' import env,hostname,domain,client_short,pod_defaults,pod_config,zk_quorum,stype,
                                     pod_name, cloud_provider,storage_cloud_provider,email_cloud_provider,
                                     hazelcast_cloud_provider,dao_storage,allinone_ha,hostname_prefix %}

# ===========================================================================================
# Purpose:
# single state to refresh pillars, grains, modules
#
# sudo salt '*xpod*' saltutil.clear_cache
# sudo salt '*xpod*' saltutil.sync_all
# sudo salt '*xpod*' saltutil.refresh_pillar
# 
# local execution example:
# sudo salt-call --local state.sls utility.state.refresh saltenv=[hyperdrive | dev |qa |uat |prod]
# ===========================================================================================

# ===========================================================================================
# Echo
# ===========================================================================================
utility_state_refresh_echo1:
  cmd.run:
    - name: echo 'context.prod.utility.state.refresh1'

utility_state_refresh_echo2:
  cmd.run:
    - name: echo 'context.prod.utility.state.refresh1 hostname ' {{ hostname }}

# ===========================================================================================
# Signal the minion to refresh the pillar data.
# ===========================================================================================
utility_state_refresh_pillar:
  module.run:
    - name: saltutil.refresh_pillar
    - refresh: True

# ===========================================================================================
# Forcibly removes all caches on a minion.
# ===========================================================================================
utility_state_clear_cache:
  module.run:
    - name: saltutil.clear_cache
    - refresh: True

# ===========================================================================================
# Sync down all of the dynamic modules from the file server for a specific environment.
# This function synchronizes custom modules, states, beacons, grains, returners, output modules, renderers, and utils.
# ===========================================================================================
utility_state_sync_all:
  module.run:
    - name: saltutil.sync_all
    - refresh: True


