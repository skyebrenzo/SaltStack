{% from 'common/env_vars.sls' import pod_defaults, pod_config, stype %}

{% set truststore_file = salt['pillar.get'](pod_defaults + ':integration_bridge:truststore_file', '') %}
{% set truststore_file = salt['pillar.get'](pod_config + ':integration_bridge:truststore_file', truststore_file) %}

{% set vanity_name = salt['pillar.get'](pod_defaults + ':vanity_name', '') %}
{% set vanity_name = salt['pillar.get'](pod_config + ':vanity_name', vanity_name) %}

{% set integration_bridge_host = salt['pillar.get'](pod_defaults + ':integration_bridge:host', vanity_name + '.symphony.com') %}
{% set integration_bridge_host = salt['pillar.get'](pod_config + ':integration_bridge:host', integration_bridge_host) %}

{% set integration_bridge_port = salt['pillar.get'](pod_defaults + ':integration_bridge:port', '8186') %}
{% set integration_bridge_port = salt['pillar.get'](pod_config + ':integration_bridge:port', integration_bridge_port) %}

{% set pod_host = salt['pillar.get'](pod_defaults + ':integration_bridge:pod:host', vanity_name + '.symphony.com') %}
{% set pod_host = salt['pillar.get'](pod_config + ':integration_bridge:pod:host', pod_host) %}

{% set pod_port = salt['pillar.get'](pod_defaults + ':integration_bridge:pod:port', '443') %}
{% set pod_port = salt['pillar.get'](pod_config + ':integration_bridge:pod:port', pod_port) %}

{% set agent_host = salt['pillar.get'](pod_defaults + ':integration_bridge:agent:host', vanity_name + '.symphony.com') %}
{% set agent_host = salt['pillar.get'](pod_config + ':integration_bridge:agent:host', agent_host) %}

{% set agent_port = salt['pillar.get'](pod_defaults + ':integration_bridge:agent:port', '443') %}
{% set agent_port = salt['pillar.get'](pod_config + ':integration_bridge:agent:port', agent_port) %}

{% set session_manager_host = salt['pillar.get'](pod_defaults + ':integration_bridge:session_manager:host', vanity_name + '.symphony.com') %}
{% set session_manager_host = salt['pillar.get'](pod_config + ':integration_bridge:session_manager:host', session_manager_host) %}

{% set session_manager_port = salt['pillar.get'](pod_defaults + ':integration_bridge:session_manager:port', '8444') %}
{% set session_manager_port = salt['pillar.get'](pod_config + ':integration_bridge:session_manager:port', session_manager_port) %}

{% set key_manager_host = salt['pillar.get'](pod_defaults + ':integration_bridge:key_manager:host', vanity_name + '.symphony.com') %}
{% set key_manager_host = salt['pillar.get'](pod_config + ':integration_bridge:key_manager:host', key_manager_host) %}

{% set key_manager_port = salt['pillar.get'](pod_defaults + ':integration_bridge:key_manager:port', '443') %}
{% set key_manager_port = salt['pillar.get'](pod_config + ':integration_bridge:key_manager:port', key_manager_port) %}

{% set key_manager_auth_host = salt['pillar.get'](pod_defaults + ':integration_bridge:key_manager_auth:host', key_manager_host) %}
{% set key_manager_auth_host = salt['pillar.get'](pod_config + ':integration_bridge:key_manager_auth:host', key_manager_auth_host) %}

{% set key_manager_auth_port = salt['pillar.get'](pod_defaults + ':integration_bridge:key_manager_auth:port', '8444') %}
{% set key_manager_auth_port = salt['pillar.get'](pod_config + ':integration_bridge:key_manager_auth:port', key_manager_auth_port) %}

{% set base = salt['pillar.get'](pod_defaults + ':integration_bridge:base', {}) %}
{% set base = salt['pillar.get'](pod_config + ':integration_bridge:base', base) %}

{% set apps = salt['pillar.get'](pod_defaults + ':integration_bridge:apps', {}) %}
{% set apps = salt['pillar.get'](pod_config + ':integration_bridge:apps', apps) %}

{% set passwords = salt['pillar.get'](pod_defaults + ':integration_bridge:passwords', {}) %}
{% set passwords = salt['pillar.get'](pod_config + ':integration_bridge:passwords', passwords) %}

{% set provisioning_user = salt['pillar.get'](pod_defaults + ':integration_bridge:provisioning_user', '') %}
{% set provisioning_user = salt['pillar.get'](pod_config + ':integration_bridge:provisioning_user', provisioning_user) %}

{% set install_keymanager = salt['pillar.get'](pod_defaults + ':install_keymanager', True) %}
{% set install_keymanager = salt['pillar.get'](pod_config + ':install_keymanager', install_keymanager) %}

{% set eula = salt['pillar.get'](pod_defaults + ':eula') %}
{% set eula = salt['pillar.get'](pod_config + ':eula', eula) %}
{% set eula = salt['grains.get']('eula', eula) %}
{% if eula is not defined or eula == '' or eula == 'na' %}
  {% set eula = 'trial' %}
{% endif %}
{% set eula = eula|upper %}

{% set apps_enabled = salt['pillar.get'](pod_defaults + ':integration_bridge:apps_enabled', False) %}

{% if eula == 'BUSINESS' %}
  {% set apps_enabled = True %}
{% elif eula == 'ENTERPRISE' %}
  {% set apps_enabled = False %}
{% endif %}

{% set apps_enabled = salt['pillar.get'](pod_config + ':integration_bridge:apps_enabled', apps_enabled) %}

{% set ib_provision = salt['grains.get']('provision_integration_bridge', False) %}
{% set ib_provision = ib_provision or (stype == 'integration-bridge_boot' or 'integration-bridge_boot' in stype) %}

{% set ib_host = ((install_keymanager or eula == 'PUBLIC') and (stype == 'integration-bridge' or 'integration-bridge' in stype)) %}
