{% from 'common/env_vars.sls' import env,pod_region,pod_defaults,pod_config,hostname,domain %}

{% set dir_root_pw = salt['pillar.get']('ensemble:ds:dir_root_pw') %}
{% set dir_root_pw = salt['pillar.get'](pod_defaults + ':dir_root_pw', dir_root_pw) %}
{% set dir_root_pw = salt['pillar.get'](pod_config + ':dir_root_pw', dir_root_pw) %}
{% set dir_root_pw = salt['grains.get']('dir_root_pw', dir_root_pw) %}

{% set dir_admin_pw = salt['pillar.get']('ensemble:ds:dir_admin_pw') %}
{% set dir_admin_pw = salt['pillar.get'](pod_defaults + ':dir_admin_pw', dir_admin_pw) %}
{% set dir_admin_pw = salt['pillar.get'](pod_config + ':dir_admin_pw', dir_admin_pw) %}
{% set dir_admin_pw = salt['grains.get']('dir_admin_pw', dir_admin_pw) %}

{% set dir_proxy_pw = salt['pillar.get']('ensemble:proxy:dir_proxy_pw') %}
{% set dir_proxy_pw = salt['pillar.get'](pod_defaults + ':dir_proxy_pw', dir_proxy_pw) %}
{% set dir_proxy_pw = salt['pillar.get'](pod_config + ':dir_proxy_pw', dir_proxy_pw) %}
{% set dir_proxy_pw = salt['grains.get']('dir_proxy_pw', dir_proxy_pw) %}

{% set keystore_pw = salt['pillar.get']('ensemble:ds:keystore_pw') %}
{% set keystore_pw = salt['pillar.get'](pod_defaults + ':keystore_pw:tomcat', keystore_pw) %}
{% set keystore_pw = salt['pillar.get'](pod_config + ':keystore_pw:tomcat', keystore_pw) %}
{% set keystore_pw = salt['grains.get']('keystore_pw:tomcat', keystore_pw) %}

{% set dir_rapi_log_level = salt['pillar.get']('ensemble:rapi:log_level', 'WARN') %}
{% set dir_rapi_log_level = salt['pillar.get'](pod_defaults + ':dir_rapi_log_level',  dir_rapi_log_level) %}
{% set dir_rapi_log_level = salt['pillar.get'](pod_config + ':dir_rapi_log_level', dir_rapi_log_level) %}
{% set dir_rapi_log_level = salt['grains.get']('dir_rapi_log_level', dir_rapi_log_level) %}

{% if grains['ldap_host'] is defined %}
  {% set ldap_host = salt['grains.get']('ldap_host', ldap_host) %}
{% else %}
  {% set ldap_host = hostname.replace("ensrapi", "ensds") %}
{%endif %}
