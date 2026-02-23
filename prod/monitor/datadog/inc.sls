{% from 'common/env_vars.sls' import env,hostname,domain,pod_config,pod_defaults,repo_base_url,pod_name,stype  %}
{% set default_settings = {
    'datadog': {
        'config': {},
        'checks': {},
        'metrics': {},
        'install_settings': {},
        'check_rtc_cluster': {},
    }
}%}

{% set datadog_agent_version_stable = '7.25.0-1' %}
{% set datadog = salt['pillar.get']('datadog', default=default_settings.datadog, merge=True) %}
{% set config_folder = salt['pillar.get']('datadog:install_settings:config_folder', '/etc/datadog-agent') %}
{% set config_file = salt['pillar.get']('datadog:install_settings:config_file', 'config_file') %}
{% set datadog_enable = salt['pillar.get'](pod_defaults + ':datadog_enable', False ) %}
{% set datadog_enable = salt['pillar.get'](pod_config + ':datadog_enable', datadog_enable ) %}
{% set datadog_agent_version = salt['pillar.get'](pod_defaults + ':datadog:agent_version', datadog_agent_version_stable) %}
{% set datadog_agent_version = salt['pillar.get'](pod_config + ':datadog:agent_version', datadog_agent_version ) %}

{% if datadog_agent_version != 'latest' and datadog_agent_version != '' %}
  {% set datadog_agent_version_major = datadog_agent_version.split('.')[0] %}
  {% set datadog_agent_version_minor = datadog_agent_version.split('.')[1] %}
{% endif %}

{% set datadog_rpm_url = salt['pillar.get']('datadog:install_settings:rpm_url', 'https://yum.datadoghq.com') %}
{% set datadog_gpg_key_url  = '%s/%s'| format(datadog_rpm_url,'DATADOG_RPM_KEY_CURRENT.public') %}
{% set datadog_gpg_key_url_public = '%s/%s'| format(datadog_rpm_url,'DATADOG_RPM_KEY.public') %}
{% set min_collection_interval = salt['pillar.get'](pod_defaults + ':datadog:min_collection_interval', '60') %}

{% if datadog_agent_version_major == '7' or datadog_agent_version == 'latest' %}
    {% set rpm_path = 'stable/7' %}
    {% set dd_gpg_key = datadog_gpg_key_url %}
{%- elif datadog_agent_version_major == '6' %}
    {% set dd_gpg_key = '%s %s' | format (datadog_gpg_key_url, datadog_gpg_key_url_public) %}
    {% set rpm_path = 'stable/6' %}
{%- else %}
    {% set dd_gpg_key = '%s %s' | format (datadog_gpg_key_url, datadog_gpg_key_url_public) %}
    {% set rpm_path = 'rpm' %}
{%- endif %}

{% set file_permission_mode = 660 %}

{% if datadog_enable %}
  {% set api_key = salt['secrets.get']('pods-common/datadog')['api_key'] %}
  {% set app_salt_key = salt['secrets.get']('pods-common/datadog')['app_salt_key'] %}
  {% set api_key_gcp = salt['secrets.get']('pods-common/datadog')['api_key_gcp'] %}
  {% set app_salt_key_gcp = salt['secrets.get']('pods-common/datadog')['app_salt_key_gcp'] %}
{% else %}
  {% set app_salt_key = '' %}
  {% set api_key = '' %}
  {% set api_key_gcp = '' %}
  {% set app_salt_key_gcp = '' %}
{% endif %}

{% set gcp_account = ({"dev":"symphony-gce-dev","qa":"symphony-gce-qa","uat": "symphony-gce-uat","prod": "symphony-gce-prod","stage":"symphony-gce-stage"}) %}

#======================================
# Start of metrics configs
#======================================
{% set datadog_metrics_settings = datadog['metrics'] %}

#=======================================
# End of metrics config
#=======================================

#=========================================
#  HZ installation logic
#=========================================
{% set hz_install = false -%}
{% set hz_server = salt['grains.get']('hz_server', false) %}
{% set hz_client_only = salt['pillar.get'](pod_config + ':hz_client_only', false) %}

{% if (hz_client_only is sameas false) and ('tomcat' in stype ) -%}  # For all 1m and 3m pods
{% set hz_install = true -%}
{% endif %}

{% if hz_client_only and hz_server -%} # For clustered pod
{% set hz_install = true -%}
{% endif %}

#=========================================
#  Start of checks config
#=========================================
{% set datadog_checks_settings = datadog['checks'] %}
{% set vanity_name = salt['pillar.get'](pod_config + ':vanity_name') %}

#============================================
# DLP API RPM check installation logic
#============================================
{% set dlp_rpm_install = salt['pillar.get'](pod_config + ':dlp_rpm', false) %}
{% if hz_client_only and hz_server -%} # For clustered pod
    {% set dlp_rpm_install = false -%} # set the installation to false for HZ clients
{% endif %}

#==============================================
# Target group
#===============================================
{% set target_group =  salt['grains.get']('target_group', 'BLANK') %}

#===========================================
# Downtime config
#===========================================
{% set datadog_script = '/sbin/datadog-api-downtime.py' %}
{% set message = salt['pillar.get']('message', '') %}
{% set jira = salt['pillar.get']('jira', '') %}
{% set pod_name = salt['pillar.get']('pod_name', '') %}
{% set duration= salt['pillar.get']('duration', '') %}
{% set scope= salt['pillar.get']('scope', '') %}
{% if duration == '' %}
  {% set duration= salt['pillar.get'](pod_defaults + ':datadog_downtime_default_duration', '60' ) %}
{% endif %}

#============================================
# extra checks config
#============================================
# sre-local artifactory repo
{% set artifactory_user = salt['pillar.get'](pod_defaults + ':datadog:artifactory_user', '') %}
{% set artifactory_pswd = salt['pillar.get'](pod_defaults + ':datadog:artifactory_pswd', '') %}
{% set artifactory_repo = salt['pillar.get'](pod_defaults + ':datadog:artifactory_repo', 'https://repo.symphony.com:443/artifactory/sre-tools-local/datadog/') %}
{% set artifactory_repo_url = salt['pillar.get'](pod_defaults + ':datadog:artifactory_repo_url', 'repo.symphony.com:443/artifactory/sre-tools-local/datadog/') %}
{% set datadog_extra_pkg_dir = "/data/datadog/extra-packages/" %}
# check_ping
{% set check_ping_suffix = 'py2.py3-none-any.whl' %}
{% set check_ping_version = '1.0.2' %}
{% set check_ping_name = 'datadog_ping' %}
{% set check_ping_file  = check_ping_name ~"-"~ check_ping_version ~"-"~ check_ping_suffix %}
{% set check_ping_path = artifactory_repo_url ~"/"~ check_ping_file %}
{% set check_ping_target = salt['pillar.get'](pod_defaults + ':datadog:check_ping_target', '') %}
{% set check_ping_response_time = salt['pillar.get'](pod_defaults + ':datadog:check_ping_response_time', 'true') %}
{% set check_ping_checksum = '8c3100d4b4253d1fb2bae3fef0a76467d56d1535660f64d1b5b895f54f6bead3' %}

# hbase region datadog_hbase_regionserver_http-0.0.1-py3-none-any.whl
{% set check_hbase_regionserver_suffix = 'py3-none-any.whl' %}
{% set check_hbase_regionserver_version = '0.0.1' %}
{% set check_hbase_regionserver_name = 'datadog_hbase_regionserver_http' %}
{% set check_hbase_regionserver_file  = check_hbase_regionserver_name ~"-"~ check_hbase_regionserver_version ~"-"~ check_hbase_regionserver_suffix %}
{% set check_hbase_regionserver_path = artifactory_repo_url ~"/"~ check_hbase_regionserver_file %}
{% set check_hbase_regionserver_checksum = '49261067777993b8e5853fabae88636065af4ddad4e06b0af64cf9c664c52d56' %}


# hbase master datadog_hbase_master_http-0.0.1-py3-none-any.whl
{% set check_hbase_master_suffix = 'py3-none-any.whl' %}
{% set check_hbase_master_version = '0.0.1' %}
{% set check_hbase_master_name = 'datadog_hbase_master_http' %}
{% set check_hbase_master_file  = check_hbase_master_name ~"-"~ check_hbase_master_version ~"-"~ check_hbase_master_suffix %}
{% set check_hbase_master_path = artifactory_repo_url ~"/"~ check_hbase_master_file %}
{% set check_hbase_master_checksum = '320c802233f379ec16066eee8caf6b9377d482fe7e5689f15dfb0ea83593e116' %}


# pip
{% set pip_path = '/opt/datadog-agent/embedded/bin/pip3' %}

#======================================================
#  Integration bridge checks
#======================================================
{% set install_keymanager = salt['pillar.get'](pod_defaults + ':install_keymanager', True) %}
{% set install_keymanager = salt['pillar.get'](pod_config + ':install_keymanager', install_keymanager) %}

{% set eula = salt['pillar.get'](pod_defaults + ':eula') %}
{% set eula = salt['pillar.get'](pod_config + ':eula', eula) %}
{% set eula = salt['grains.get']('eula', eula) %}
{% if eula is not defined or eula == '' or eula == 'na' %}
  {% set eula = 'trial' %}
{% endif %}
{% set eula = eula|upper %}

{% set ib_host = ((install_keymanager or eula == 'PUBLIC') and (stype == 'integration-bridge' or 'integration-bridge' in stype)) %}

#===========================================================
#  Splunk Check
#===========================================================
{% set splunk_admin_username = salt['pillar.get']('splunk:auth:username', 'admin') %}
{% set splunk_admin_username = salt['pillar.get'](pod_defaults + ':splunk:auth:username', splunk_admin_username) %}
{% set splunk_admin_username = salt['pillar.get'](pod_config +':splunk:auth:username', splunk_admin_username ) %}
{% set splunk_admin_password = salt['pillar.get']('splunk:auth:password', 'pass') %}
{% set splunk_admin_password = salt['pillar.get'](pod_defaults + ':splunk:auth:password', splunk_admin_password) %}
{% set splunk_admin_password = salt['pillar.get'](pod_config + ':splunk:auth:password', splunk_admin_password ) %}

#============================================================
#  Firehose Check
#============================================================
{% set install_firehose = salt['grains.get']('install_firehose', True) -%}

#============================================================
#  Foxpass Client Check
#============================================================
{% set foxpass_api_key = salt['pillar.get']('pod_defaults:foxpass_api_key', '')  %}
{% set foxpass_api_url = salt['pillar.get']('pod_defaults:foxpass_api_url', '')  %}
{% set foxpass_user = salt['pillar.get']('pod_defaults:foxpass_user', 'foxpass.monitoring')  %}

#============================================================
#  RTC CS ST check
#============================================================
{% set check_rtc_cs_enable= salt['pillar.get'](pod_defaults + ':datadog:check_rtc_cs_enable', True ) %}
{% set check_rtc_cs_enable= salt['pillar.get'](pod_config + ':datadog:check_rtc_cs_enable', check_rtc_cs_enable) %}

#============================================================
#  RTC Meet check
#============================================================
{% set check_rtc_meet_enable= salt['pillar.get'](pod_defaults + ':datadog:check_rtc_meet_enable', True ) %}
{% set check_rtc_meet_enable= salt['pillar.get'](pod_config + ':datadog:check_rtc_meet_enable', check_rtc_meet_enable) %}

#============================================================
#  GCE Status global check
#============================================================
{% set gce_status_enable= salt['pillar.get'](pod_defaults + ':datadog:gce_status_enable', False ) %}
{% set gce_status_enable= salt['pillar.get'](pod_config + ':datadog:gce_status_enable', gce_status_enable) %}

#============================================================
#  WhatsApp Status check
#============================================================
{% set whatsapp_status_enable= salt['pillar.get'](pod_defaults + ':datadog:whatsapp_status_enable', False ) %}
{% set whatsapp_status_enable= salt['pillar.get'](pod_config + ':datadog:whatsapp_status_enable', whatsapp_status_enable) %}

#============================================================
#  Shell check / Vault Get command
#============================================================
{% set check_vault_get_enable= salt['pillar.get'](pod_defaults + ':datadog:check_vault_get_enable', False ) %}
{% set check_vault_get_enable= salt['pillar.get'](pod_config + ':datadog:check_vault_get_enable', check_vault_get_enable) %}

#============================================================
#  Shell check / HBase hbck and HDFS fsck command
#============================================================
{% if hostname.endswith('-all') or hostname.endswith('-aha1') or hostname.endswith('-hbs1') or hostname.endswith('-hbase1') %}
{% set check_hbase_healthcheck_enable= salt['pillar.get'](pod_defaults + ':datadog:check_hbase_healthcheck_enable', False ) %}
{% set check_hbase_healthcheck_enable= salt['pillar.get'](pod_config + ':datadog:check_hbase_healthcheck_enable', check_hbase_healthcheck_enable) %}
{% else %}
{% set check_hbase_healthcheck_enable= False %}
{% endif %}

#============================================================
#  Shell misc / Shell command to metric
#============================================================
{% set check_shell_misc_enable= salt['pillar.get'](pod_defaults + ':datadog:check_shell_misc_enable', False ) %}
{% set check_shell_misc_enable= salt['pillar.get'](pod_config + ':datadog:check_shell_misc_enable', check_shell_misc_enable) %}
{% set check_shell_misc_metrics= salt['pillar.get'](pod_defaults + ':datadog:check_shell_misc_metrics', {} ) %}
{% set check_shell_misc_metrics= salt['pillar.get'](pod_config + ':datadog:check_shell_misc_metrics', check_shell_misc_metrics) %}

#============================================================
#   Some config variables
#============================================================
{% set pod_region = salt['pillar.get'](pod_config + ':region') %}
{% set pod_topology = salt['pillar.get'](pod_config + ':topology') %}
{% set pod_id = salt['pillar.get'](pod_config + ':pod_id') %}
{% set cloudprovider = salt['pillar.get'](pod_defaults + ':cloud_provider') %}
#  Read the off switch for mongo monitoring
{% set atlas_migrated = salt['grains.get']('atlas_migrated', False) %}
