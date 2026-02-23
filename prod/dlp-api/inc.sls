{% from 'common/env_vars.sls' import pod_defaults, pod_config %}

{% set dlp_rpm = salt['pillar.get'](pod_defaults + ':dlp_rpm', false) %}
{% set dlp_rpm = salt['pillar.get'](pod_config + ':dlp_rpm', dlp_rpm) %}

{% set dlp_version = salt['pillar.get'](pod_defaults + ':dlp_api_version', '2.0.3-0.x86_64') %}
{% set dlp_version = salt['pillar.get'](pod_config + ':dlp_api_version', dlp_version) %}

{% set dlp_install_dir = '/opt/symphony/dlp-api' %}

{% set dlp_log_dir = '/data/symphony/dlp-api/logs' %}

{% set dlp_log_level = salt['pillar.get'](pod_defaults + ':dlp_log_level', 'INFO') %}
{% set dlp_log_level = salt['pillar.get'](pod_config + ':dlp_log_level', dlp_log_level) %}

{% set dlp_console_log_level = salt['pillar.get'](pod_defaults + ':dlp_console_log_level', 'ERROR') %}
{% set dlp_console_log_level = salt['pillar.get'](pod_config + ':dlp_console_log_level', dlp_console_log_level) %}

{% set dlp_user = 'dlp' %}
{% set dlp_group = 'dlp' %}
{% set dlp_healthcheck_port = '8077' %}
{% set dlp_service_port = '8076' %}

{% set ceservice_pw = salt['pillar.get'](pod_config + ':ceservice_pw', '') %}
