{% from 'common/env_vars.sls' import hostname,domain,
                                     pod_defaults,pod_config,pod_region,
                                     client_short,
                                     hostname_prefix,
                                     allinone,allinone_ha,pod_name %}

{% from 'infra/security/assets/inc.sls' import security_apps_dir %}

{% set user  =  'nginx'  %}
{% set group =  'nginx' %}
{% set certs_dir = '/data/nginx/certs' %}
{% set logs_dir = '/data/nginx/log' %}
{% set nginx_root_conf_dir = '/etc/nginx' %}
{% set conf_dir = nginx_root_conf_dir +'/conf.d' %}

# ==========================================================
# Certs & Keystores
# ==========================================================
include:
  - infra.security.assets.inc

{% set cert =  security_apps_dir %}

{% set webapps_conf_dir = nginx_root_conf_dir +'/webapps' %}
{% set micros_conf_dir = nginx_root_conf_dir +'/micros' %}

{% set elb_external = salt['grains.get']('elb_external', client_short) %}
{% set redirect_ssl_url = 'https://' + elb_external + '.' + domain %}

{% set vanity_name = salt['pillar.get'](pod_config + ':vanity_name') %}

{% set vanity_name_cert =  pod_name+'-public-chain.pem' %}
{% set vanity_name_key =  pod_name+'-private.pem' %}

{% set client_max_body_size = salt['pillar.get'](pod_config + ':max_post_size', '25m') %}
{% set enable_xframe = salt['pillar.get'](pod_config + ':enable_xframe', 'false') %}

{% if allinone_ha %}
  {% set sftphost = salt['grains.get']('sftp_host', hostname_prefix + "-aha1." + domain ) %}
  {% set default_ib_remediation_host = salt['grains.get']('default_ib_remediation_host', hostname_prefix + "-aha2." + domain) %}
  {% set default_agent_api_host = salt['grains.get']('default_ib_remediation_host', hostname_prefix + "-aha2." + domain) %}
{% else %}
  {% set sftphost = hostname + '.' + domain %}
  {% set default_ib_remediation_host = "127.0.0.1" %}
  {% set default_agent_api_host = "127.0.0.1" %}
{% endif %}

{% set remediation_host = salt ['pillar.get'](pod_config + ':remediation_host', default_ib_remediation_host) %}
{% set agent_api_host = salt ['pillar.get'](pod_config + ':remediation_host', default_agent_api_host) %}
{% set configurator_host = salt['pillar.get'](pod_config + ':configurator_host', '127.0.0.1') %}
{% set integration_host = salt['pillar.get'](pod_config + ':integration_host', '127.0.0.1') %}
{% set firehose_host = salt ['pillar.get'](pod_config + ':firehose_host', '127.0.0.1') %}

{% set global_avatar = salt ['pillar.get'](pod_defaults + ':global_avatar_bucket') %}

{% set zone_all_rate_limit = salt ['pillar.get'](pod_defaults + ':nginx_zone_all_rate_limit', '2000') %}
{% set zone_all_rate_limit = salt ['pillar.get'](pod_config + ':nginx_zone_all_rate_limit', zone_all_rate_limit) %}

{% set zone_all_burst_limit = salt ['pillar.get'](pod_defaults + ':nginx_zone_all_burst_limit', '500') %}
{% set zone_all_burst_limit = salt ['pillar.get'](pod_config + ':nginx_zone_all_burst_limit', zone_all_burst_limit) %}

{% set enable_cloud_watch_limit = salt['pillar.get'](pod_defaults + ':enable_cloud_watch_limit', True) %}

{% set limit_req_key = salt ['pillar.get'](pod_defaults + ':nginx_limit_req_key', '$binary_remote_addr') %}
{% set limit_req_key = salt ['pillar.get'](pod_config + ':nginx_limit_req_key', limit_req_key) %}

{% set download_attachment_limit_conn = salt ['pillar.get'](pod_defaults + ':nginx_download_attachment_limit_conn', '100') %}
{% set download_attachment_limit_conn = salt ['pillar.get'](pod_config + ':nginx_download_attachment_limit_conn', download_attachment_limit_conn) %}

{% set keepalive_timeout = salt ['pillar.get'](pod_defaults + ':nginx_keepalive_timeout', '65') %}
{% set keepalive_timeout = salt ['pillar.get'](pod_config + ':nginx_keepalive_timeout', keepalive_timeout) %}

{% set cep = salt['pillar.get'](pod_defaults + ':cep', False) %}
{% set cep = salt['pillar.get'](pod_config + ':cep', cep) %}
{% set cep_whitelist_enable = salt['pillar.get'](pod_defaults + ':cep_whitelist_enable', False) %}
{% set cep_whitelist_enable = salt['pillar.get'](pod_config   + ':cep_whitelist_enable', cep_whitelist_enable) %}
{% set cep_whitelist = salt['pillar.get'](pod_config   + ':cep_whitelist', 'all') %}

{% set nginx_admin_console_auth_request_enabled = salt['pillar.get'](pod_defaults + ':nginx_admin_console_auth_request_enabled', True) %}
{% set nginx_admin_console_auth_request_enabled = salt['pillar.get'](pod_config + ':nginx_admin_console_auth_request_enabled', nginx_admin_console_auth_request_enabled) %}

{% set legacy_integration_bridge_enabled = salt['pillar.get'](pod_defaults + ':legacy_integration_bridge_enabled', False) %}
{% set legacy_integration_bridge_enabled = salt['pillar.get'](pod_config + ':legacy_integration_bridge_enabled', legacy_integration_bridge_enabled) %}

{% set admin_whitelist_enable = salt['pillar.get'](pod_defaults + ':admin_whitelist_enable', False) %}
{% set admin_whitelist_enable = salt['pillar.get'](pod_config   + ':admin_whitelist_enable', admin_whitelist_enable) %}
{% set admin_whitelist = salt['pillar.get'](pod_config   + ':admin_whitelist', 'all') %}

{% set healthcheck_whitelist_enable = salt['pillar.get'](pod_defaults + ':healtcheck_whitelist_enable', False) %}
{% set healtcheck_whitelist_enable = salt['pillar.get'](pod_config   + ':healthcheck_whitelist_enable', admin_whitelist_enable) %}

{% set healthcheck_whitelist = salt['pillar.get'](pod_defaults   + ':healthcheck_whitelist', 'all') %}
{% set healthcheck_whitelist = salt['pillar.get'](pod_config   + ':healthcheck_whitelist', 'all') %}
{% set enable_allowed_domains  = salt['pillar.get'](pod_config + ':enable_allowed_domains', True) %}
{% set allowed_domains    = salt['pillar.get'](pod_config + ':allowed_domains') %}
{% if allowed_domains is not defined or allowed_domains == '' %}
    {% set allowed_domains = salt['pillar.get'](pod_defaults + ':allowed_domains') %}
{% endif %}
{% set thirdparty_allowed_domains = salt['pillar.get'](pod_defaults + ':thirdparty_allowed_domains', []) %}

{% set nameserver = '' %}
{% set nameservers_list = salt['grains.get']('dns:nameservers') %}
{% if (nameservers_list is defined) and nameservers_list %}
{% set nameserver = nameservers_list[0] %}
{% endif %}

{% set micro_services = salt['pillar.get'](pod_config + ':micro_services', []) %}

{% set host_ip = salt['grains.get']('ec2:private_ip', '') -%}

{# figure out the private ip -#}
{% if salt['grains.get']('ec2:private_ip', '') -%}
  {% set host_ip = salt['grains.get']('ec2:private_ip', '') -%}
{% else -%}
{# if this fails pull the salt network interface -#}
{% if salt['grains.get']('ip4_interfaces:eth0') is defined %}
   {% set host_ip = salt['grains.get']('ip4_interfaces:eth0', '')[0] -%}
{% endif %}
{% if salt['grains.get']('ip4_interfaces:ens3') is defined -%}
   {% set host_ip = salt['grains.get']('ip4_interfaces:ens3', '')[0] -%}
{% endif %}
{% endif -%}

{% set report_a_problem__url = salt['pillar.get'](pod_config + ':report_a_problem__url', 'https://report-a-problem-6kinrupbka-ew.a.run.app' ) %}

{# define the mtlb sub-domain; should be just mtlb by default -#}
{% set mtlb_subdomain = salt['pillar.get'](pod_defaults + ':mtlb_subdomain', 'mtlb') %}
{% set mtlb_subdomain = salt['pillar.get'](pod_config + ':mtlb_subdomain', mtlb_subdomain) %}

{% set sms_api_gateway = salt['pillar.get'](pod_defaults + ':sms_api_gateway', '') %}
{% set sms_api_gateway = salt['pillar.get'](pod_config + ':sms_api_gateway', sms_api_gateway) %}

{% set federation_gw = salt['pillar.get'](pod_defaults + ':federation_gw', '') %}
{% set federation_gw = salt['pillar.get'](pod_config + ':federation_gw', federation_gw) %}

{% set admin_console_startpage_redirect_enabled = salt['pillar.get'](pod_defaults + ':admin_console_startpage_redirect_enabled', True) %}
{% set admin_console_startpage_redirect_enabled = salt['pillar.get'](pod_config + ':admin_console_startpage_redirect_enabled', admin_console_startpage_redirect_enabled) %}

{% set login_page_startpage_redirect_enabled = salt['pillar.get'](pod_defaults + ':login_page_startpage_redirect_enabled', True) %}
{% set login_page_startpage_redirect_enabled = salt['pillar.get'](pod_config + ':login_page_startpage_redirect_enabled', login_page_startpage_redirect_enabled) %}

{% set embed_startpage_redirect_enabled = salt['pillar.get'](pod_defaults + ':embed_startpage_redirect_enabled', True) %}
{% set embed_startpage_redirect_enabled = salt['pillar.get'](pod_config + ':embed_startpage_redirect_enabled', embed_startpage_redirect_enabled) %}

{# lists of pod regions grouped by mt regions #}
{% set ap = ['ap-east-1','ap-south-1','ap-northeast-1','ap-northeast-2','ap-southeast-1','ap-southeast-2','asia-east1','asia-east2','asia-northeast1','asia-northeast2','asia-south1','asia-southeast1','australia-southeast1'] %}
{% set eu = ['eu-west-1','eu-west-2','eu-west-3','eu-north-1','eu-central-1','europe-north1','europe-west1','europe-west2','europe-west3','europe-west4','europe-west6'] %}
{% set us = ['us-east-1','us-east-2','us-west-1','us-west-2','ca-central-1','sa-east-1','northamerica-northeast1','southamerica-east1','us-central1','us-east1','us-east4','us-west1','us-west2'] %}

{# mt_region_primary an mt region closest to the pod region #}
{% set mt_region_primary = 'us-east-1' %}
{% if pod_region in ap %}
  {% set mt_region_primary = 'ap-southeast-1' %}
{% elif pod_region in eu %}
  {% set mt_region_primary = 'eu-west-1' %}
{% endif %}

{# SRE-9351: enable cache for startpage static content -#}
{% set mt_cache_statics = salt['pillar.get'](pod_defaults + ':mt_cache_statics', False) %}
{% set mt_cache_statics = salt['pillar.get'](pod_config + ':mt_cache_statics', mt_cache_statics) %}