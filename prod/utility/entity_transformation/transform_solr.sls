{% from 'common/env_vars.sls' import pod_defaults, pod_config %}

# ===========================================================================================
# Purpose:
# run wenger with 2 arguments: 1) pod specific entity key 2) env wide entity key
# wenger will decrypt solr objects using pod specific entity key and re-encrypt using env wide entity key
#
# sudo salt state.sls utility.entity_transformation.transform_wenger saltenv=[dev |qa |uat |stage |prod]
# ===========================================================================================

# ===========================================================================================
## get the environment wide and pod specific entity keys
# ===========================================================================================
{% set entity_key_pod_specific  = salt['pillar.get'](pod_config    + ':relay_entity_key', '') %}
{% set entity_key_env_wide      = salt['pillar.get'](pod_defaults  + ':default_relay_entity_key', '') %}

transform_solr_entity_echo1:
  cmd.run:
    - name: echo 'entity_key_pod_specific' {{ entity_key_pod_specific }}

transform_solr_entity_echo2:
  cmd.run:
    - name: echo 'entity_key_env_wide' {{ entity_key_env_wide }}

transform_solr_entity_objects:
  cmd.run:
    - name: ./wenger.sh filter-transformer  {{ entity_key_pod_specific }}  {{ entity_key_env_wide }}
    - cwd: /data/utils/sbin
