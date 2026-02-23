# Example:
# this is to list out the instances whose eula is 'business'
# salt <minion> state.apply symphony.list_targets saltenv=prod pillar='{"target_eula": "business"}'

{% from 'common/env_vars.sls' import hostname, pod_defaults,pod_config %}
{% set target_eula = salt['pillar.get']('target_eula') %}

{% set eula_type = salt['grains.get']('eula', '') %}

{% if eula_type is not defined or eula_type == '' %}
  {% set eula_type = salt['pillar.get'](pod_config + ':eula') %}
  {% if eula_type is not defined or eula_type == '' %}
    {% set eula_type = salt['pillar.get'](pod_defaults + ':eula') %}
  {% endif %}
{% endif %}

{% if eula_type  == target_eula %}
list_eula:
   cmd.run:
   - name: echo {{ hostname }}
{% endif %}
