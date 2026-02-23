{% from 'common/env_vars.sls' import pod_region,pod_defaults,pod_config,env %}

{% set vers_major = salt['pillar.get']('vers_major') %}
{% set vers_minor = salt['pillar.get']('vers_minor') %}
{% set vers_patch = salt['pillar.get']('vers_patch') %}

{# get symphony version from grains #}
{% if vers_major is not defined or vers_major == '' %}
{% set vers_major = salt['grains.get']('vers_major') %}
{% endif %}
{% if vers_minor is not defined or vers_minor == '' %}
{% set vers_minor = salt['grains.get']('vers_minor') %}
{% endif %}
{% if vers_patch is not defined or vers_patch == '' %}
{% set vers_patch = salt['grains.get']('vers_patch') %}
{% endif %}

{# get symphony version from pod_config #}
{% if vers_major is not defined or vers_major == '' %}
{% set vers_major = salt['pillar.get'](pod_config + ':vers_major') %}
{% endif %}
{% if vers_minor is not defined or vers_minor == '' %}
{% set vers_minor = salt['pillar.get'](pod_config + ':vers_minor') %}
{% endif %}
{% if vers_patch is not defined or vers_patch == '' %}
{% set vers_patch = salt['pillar.get'](pod_config + ':vers_patch') %}
{% endif %}

{# get symphony version from defaults - set fail-safe values #}
{% if vers_major is not defined or vers_major == '' %}
{% set vers_major = salt['pillar.get'](pod_defaults + ':vers_major', '1') %}
{% endif %}
{% if vers_minor is not defined or vers_minor == '' %}
{% set vers_minor = salt['pillar.get'](pod_defaults + ':vers_minor', '0') %}
{% endif %}
{% if vers_patch is not defined or vers_patch == '' %}
{% set vers_patch = salt['pillar.get'](pod_defaults + ':vers_patch', '0') %}
{% endif %}

