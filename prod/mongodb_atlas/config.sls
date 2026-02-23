#===============================================================================
# MongoDB Atlas configuration (Hercules)
#-------------------------------------------------------------------------------
# Provides all MongoDB Atlas configurations to be used by Salt state scripts.
#
# The configurations present in this file are only available if a pillar file
# for the pod is present in /srv/pillar/{env}/mongodb_atlas/{pod_name}.sls.
#
# The pillar file /srv/pillar/{env}/mongodb_atlas/{pod_name}.sls is created and
# managed by Hercules SRE Jenkins (job hercules-cluster). It is created when a
# new MongoDB Atlas cluster is created by the Jenkins job.
#===============================================================================

{% set mongo_org_shell_version = '4.0.9' %}

# Flag indicating if MongoDB Atlas is enabled for the pod.
{% set mongodb_atlas_active = False %}

{% if salt['pillar.get']('mongodb_atlas:state', 'inactive') == 'active' %}
  {% set mongodb_atlas_active = True %}

  #----------------------------------------------------------------------------
  {% set mongodb_atlas_hosts = salt['pillar.get']('mongodb_atlas:hosts') | join(',') %}

  {% set mongodb_atlas_replica_set = salt['pillar.get']('mongodb_atlas:replica_set', '') %}
  {% set mongodb_atlas_username = salt['pillar.get']('mongodb_atlas:username') %}
  {% set mongodb_atlas_password = salt['pillar.get']('mongodb_atlas:password') %}
  {% set mongodb_atlas_auth_type = salt['pillar.get']('mongodb_atlas:auth_type') %}
  #----------------------------------------------------------------------------

  # SSM Path used to configure MongoDB access in SBE only
  {% set mongodb_atlas_ssm_path = salt['pillar.get']('mongodb_atlas:ssm_path') %}

{% endif %}

# Minion elected to have a role of mongo client executor. Shell scripts
# accessing mongodb must be executed in this minion as legacy MongoDB minion
# might not be present.
{% set mongodb_atlas_client_minion = salt['pillar.get']('mongodb_atlas:client_minion', '') %}
