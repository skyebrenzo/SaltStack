{% from 'common/env_vars.sls' import env, stype, os, hostname, pod_config, pod_defaults %}

## ================================================================================================================================
## See infra/security/assets/README.txt for details
##
## Set the variables used by states under security.assets
##
## security_assets_source_dir     = assets/sym/godaddy/wildcard/chat/symphony.com2_20170911_v3
## security_assets_target_dir     = symphony.com3        <<---  update this directory with new artifacts
## security_apps_dir              = symphony.com2        <<<--- used by application salt states...
##
## security_symphony_ca_asset_dir = assets/sym/symphony_ca/wildcard/chat/current
##
## ================================================================================================================================

{% set security_assets_source_dir = salt['pillar.get'](pod_defaults + ':security:assets_source_dir', 'assets/wildcard/current') %}
{% set security_assets_source_dir = salt['pillar.get'](pod_config   + ':security:assets_source_dir', security_assets_source_dir) %}

{% set security_assets_target_dir = salt['pillar.get'](pod_defaults + ':security:assets_target_dir', 'symphony.com3') %}
{% set security_assets_target_dir = salt['pillar.get'](pod_config   + ':security:assets_target_dir', security_assets_target_dir) %}

{% set security_apps_dir          = salt['pillar.get'](pod_defaults + ':security:apps_dir', 'symphony.com2') %}
{% set security_apps_dir          = salt['pillar.get'](pod_config   + ':security:apps_dir', security_apps_dir) %}

{% set security_symphony_ca_asset_dir = salt['pillar.get'](pod_defaults + ':security:symphony_ca_assets_dir', 'assets-public/symphony_ca/current') %}
{% set security_symphony_ca_asset_dir = salt['pillar.get'](pod_config   + ':security:symphony_ca_assets_dir', security_symphony_ca_asset_dir) %}

infra_security_assets_install_cert_assets_source_dir_echo:
  cmd.run:
    - name: echo 'security_assets_source_dir' {{ security_assets_source_dir }}

infra_security_assets_install_cert_assets_target_dir_echo:
  cmd.run:
    - name: echo 'security_assets_target_dir' {{ security_assets_target_dir }}

infra_security_assets_install_cert_apps_dir_echo:
  cmd.run:
    - name: echo 'security_apps_dir' {{ security_apps_dir }}

infra_security_assets_symphony_ca_dir_echo:
  cmd.run:
    - name: echo 'security_symphony_ca_asset_dir' {{ security_symphony_ca_asset_dir }}

