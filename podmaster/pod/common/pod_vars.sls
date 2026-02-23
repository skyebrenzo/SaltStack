#------------------------------------------------------------------------------
# pillar value that must be send though parameters
#------------------------------------------------------------------------------

{% set pod_logicalName = salt['pillar.get']('logicalName', '') %}

# READ FROM DATA MODEL
{% set pod_clientShortName = salt['pillar.get']('datamodel:' + pod_logicalName + ':clientShortName', '') %}
{% set pod_group           = salt['pillar.get']('datamodel:' + pod_logicalName + ':group', '')  %}
{% set pod_env             = salt['pillar.get']('datamodel:' + pod_logicalName + ':env', '') %}
{% set pod_type            = salt['pillar.get']('datamodel:' + pod_logicalName + ':type', '') %}
{% set pod_logicalRegion   = salt['pillar.get']('datamodel:' + pod_logicalName + ':logicalRegion', '') %}
{% set pod_instanceIndex   = salt['pillar.get']('datamodel:' + pod_logicalName + ':instanceIndex', '') %}
{% set pod_providerProfile = salt['pillar.get']('datamodel:' + pod_logicalName + ':providerProfile', '') %}
{% set pod_providerRegion  = salt['pillar.get']('datamodel:' + pod_logicalName + ':providerRegion', '') %}
{% set pod_cidr            = salt['pillar.get']('datamodel:' + pod_logicalName + ':cidr', '') %}
{% set pod_vanityName      = salt['pillar.get']('datamodel:' + pod_logicalName + ':vanityName', '') %}

{% if pod_vanityName == '' %}
  {% set pod_vanityName = pod_logicalName %}
{% endif %}
