{% from 'common/env_vars.sls' import env,pod_name, pod_eid, pod_defaults, pod_config, pod_type %}
{% from 'nginx/inc.sls' import user,group,micros_conf_dir,vanity_name,mtlb_subdomain, sms_api_gateway, federation_gw, mt_region_primary, mt_cache_statics %}

{# client_bff_st (default value: false) can be used to avoid conflicts on pods with single tenant version of microservice #}
{% set client_bff_st = salt['pillar.get'](pod_defaults + ':client-bff:st', false) -%}
{% set client_bff_st = salt['pillar.get'](pod_config + ':client-bff:st', client_bff_st) -%}
{% set rtc_cs_st = salt['pillar.get'](pod_defaults + ':rtc:cs:st', false) -%}
{% set rtc_cs_st = salt['pillar.get'](pod_config + ':rtc:cs:st', rtc_cs_st) -%}
{% set rtc_target_cs_cluster = salt['pillar.get'](pod_defaults + ':rtc:target_cs_cluster', '') -%}
{% set rtc_target_cs_cluster = salt['pillar.get'](pod_config + ':rtc:target_cs_cluster', rtc_target_cs_cluster) -%}

{# tenant microservices list and keymanager pillars are used to define if an mt config should be generated for agent #}
{% if pod_type == 'chat' or pod_type == 'cep' %}
{% set micro_services_map = salt['pillar.get']('micro_services:single:' + pod_name + ':services_list', {}) %}
{% elif pod_type == 'mt' %}
{% set micro_services_map = salt['pillar.get']('micro_services:multi:services_list', {}) %}
{% else %}
{% set micro_services_map = {} %}
{% endif %}

{% set install_keymanager = salt['pillar.get'](pod_defaults + ':install_keymanager', True) %}
{% set install_keymanager = salt['pillar.get'](pod_config + ':install_keymanager', install_keymanager) %}

{% set mt_env = env %}

{# Map to get corresponding GCP region from AWS region #}
{% set gcp_region_map = salt['pillar.get'](pod_defaults +':gcp_region_map', {}) %}
{% set gcp_region_map = salt['pillar.get'](pod_config + ':gcp_region_map', gcp_region_map) %}

{# Map to get corresponding GCP Kong domain from AWS region #}
{% set gcp_kong_domain_map = salt['pillar.get'](pod_defaults +':gcp_kong_domain_map', {}) %}
{% set gcp_kong_domain_map = salt['pillar.get'](pod_config + ':gcp_kong_domain_map', gcp_kong_domain_map) %}

{% set provider = 'aws' %}
{% set biosversion = salt['grains.get']('biosversion') %}
{% if biosversion == 'Google' %}
  {% set provider = 'gcp' %}
{% endif %}

nginx_micros_client_bff:
  file.managed:
    - name: {{ micros_conf_dir }}/micros_client-bff.conf
    - source: salt://nginx/microservices/templates/mt.jinja
    - user: {{ user }}
    - group: {{ group }}
    - mode: 664
    - template: jinja
    - defaults:
        path: '/client-bff'
        provider: '{{ provider }}'
        vanity_name: '{{ vanity_name }}'
        pod_name: '{{ pod_name }}'
        st: {{ client_bff_st }}
        mt_region_primary: '{{ mt_region_primary }}'
        mt_env: '{{ mt_env }}'
        mtlb_subdomain: '{{ mtlb_subdomain }}'

{% if install_keymanager == True and 'agent' not in micro_services_map.keys() %}
nginx_micros_agent:
  file.managed:
    - name: {{ micros_conf_dir }}/micros_agent.conf
    - source: salt://nginx/microservices/templates/mt.jinja
    - user: {{ user }}
    - group: {{ group }}
    - mode: 664
    - template: jinja
    - defaults:
        path: '/agent'
        provider: '{{ provider }}'
        vanity_name: '{{ vanity_name }}'
        pod_name: '{{ pod_name }}'
        st: false
        mt_region_primary: '{{ mt_region_primary }}'
        mt_env: '{{ mt_env }}'
        mtlb_subdomain: '{{ mtlb_subdomain }}'
        pod_eid: '{{ pod_eid }}'
{% endif %}

nginx_micros_command_manager:
  file.managed:
    - name: {{ micros_conf_dir }}/micros_command_manager.conf
    - source: salt://nginx/microservices/templates/mt.jinja
    - user: {{ user }}
    - group: {{ group }}
    - mode: 664
    - template: jinja
    - defaults:
        path: '/command-manager'
        provider: '{{ provider }}'
        vanity_name: '{{ vanity_name }}'
        pod_name: '{{ pod_name }}'
        st: false
        mt_region_primary: '{{ mt_region_primary }}'
        mt_env: '{{ mt_env }}'
        mtlb_subdomain: '{{ mtlb_subdomain }}'
        pod_eid: '{{ pod_eid }}'

nginx_micros_command_poller:
  file.managed:
    - name: {{ micros_conf_dir }}/micros_command_poller.conf
    - source: salt://nginx/microservices/templates/mt.jinja
    - user: {{ user }}
    - group: {{ group }}
    - mode: 664
    - template: jinja
    - defaults:
        path: '/command-poller'
        provider: '{{ provider }}'
        vanity_name: '{{ vanity_name }}'
        pod_name: '{{ pod_name }}'
        st: false
        mt_region_primary: '{{ mt_region_primary }}'
        mt_env: '{{ mt_env }}'
        mtlb_subdomain: '{{ mtlb_subdomain }}'
        pod_eid: '{{ pod_eid }}'

nginx_micros_command_service:
  file.managed:
    - name: {{ micros_conf_dir }}/micros_command_service.conf
    - source: salt://nginx/microservices/templates/mt.jinja
    - user: {{ user }}
    - group: {{ group }}
    - mode: 664
    - template: jinja
    - defaults:
        path: '/command-service'
        provider: '{{ provider }}'
        vanity_name: '{{ vanity_name }}'
        pod_name: '{{ pod_name }}'
        st: false
        mt_region_primary: '{{ mt_region_primary }}'
        mt_env: '{{ mt_env }}'
        mtlb_subdomain: '{{ mtlb_subdomain }}'
        pod_eid: '{{ pod_eid }}'

nginx_micros_df2_feeder:
  file.managed:
    - name: {{ micros_conf_dir }}/micros_df2_feeder.conf
    - source: salt://nginx/microservices/templates/mt.jinja
    - user: {{ user }}
    - group: {{ group }}
    - mode: 664
    - template: jinja
    - defaults:
        path: '/datafeed2/api/v1'
        provider: '{{ provider }}'
        vanity_name: '{{ vanity_name }}'
        pod_name: '{{ pod_name }}'
        st: false
        mt_region_primary: '{{ mt_region_primary }}'
        mt_env: '{{ mt_env }}'
        mtlb_subdomain: '{{ mtlb_subdomain }}'

nginx_micros_df2_poller:
  file.managed:
    - name: {{ micros_conf_dir }}/micros_df2_poller.conf
    - source: salt://nginx/microservices/templates/mt.jinja
    - user: {{ user }}
    - group: {{ group }}
    - mode: 664
    - template: jinja
    - defaults:
        path: '/datafeed2/poller'
        provider: '{{ provider }}'
        vanity_name: '{{ vanity_name }}'
        pod_name: '{{ pod_name }}'
        st: false
        mt_region_primary: '{{ mt_region_primary }}'
        mt_env: '{{ mt_env }}'
        mtlb_subdomain: '{{ mtlb_subdomain }}'

nginx_micros_df2_streams:
  file.managed:
    - name: {{ micros_conf_dir }}/micros_df2_streams.conf
    - source: salt://nginx/microservices/templates/mt.jinja
    - user: {{ user }}
    - group: {{ group }}
    - mode: 664
    - template: jinja
    - defaults:
        path: '/stream-service'
        provider: '{{ provider }}'
        vanity_name: '{{ vanity_name }}'
        pod_name: '{{ pod_name }}'
        st: false
        mt_region_primary: '{{ mt_region_primary }}'
        mt_env: '{{ mt_env }}'
        mtlb_subdomain: '{{ mtlb_subdomain }}'

nginx_micros_df2_support:
  file.managed:
    - name: {{ micros_conf_dir }}/micros_df2_support.conf
    - source: salt://nginx/microservices/templates/mt.jinja
    - user: {{ user }}
    - group: {{ group }}
    - mode: 664
    - template: jinja
    - defaults:
        path: '/datafeed2/support'
        provider: '{{ provider }}'
        vanity_name: '{{ vanity_name }}'
        pod_name: '{{ pod_name }}'
        st: false
        mt_region_primary: '{{ mt_region_primary }}'
        mt_env: '{{ mt_env }}'
        mtlb_subdomain: '{{ mtlb_subdomain }}'

# RTC CS
nginx_micros_rtc_cs:
  file.managed:
    - name: {{ micros_conf_dir }}/micros_rtc.conf
    - source: salt://nginx/microservices/templates/mt.jinja
    - user: {{ user }}
    - group: {{ group }}
    - mode: 664
    - template: jinja
    - defaults:
        path: '/rtc'
        provider: '{{ provider }}'
        vanity_name: '{{ vanity_name }}'
        pod_name: '{{ pod_name }}'
        st: {{ rtc_cs_st }}
        mt_region_primary: '{{ mt_region_primary }}'
        mt_env: '{{ mt_env }}'
        {% if rtc_target_cs_cluster %}
        custom_headers:
          X-Symphony-RTC-CS: {{ rtc_target_cs_cluster }}
        {% endif %}

# RTC Meetings service
nginx_micros_rtc_meet:
  file.managed:
    - name: {{ micros_conf_dir }}/micros_rtc_meet.conf
    - source: salt://nginx/microservices/templates/mt.jinja
    - user: {{ user }}
    - group: {{ group }}
    - mode: 664
    - template: jinja
    - defaults:
        path: '/rtc/meet'
        provider: '{{ provider }}'
        vanity_name: '{{ vanity_name }}'
        pod_name: '{{ pod_name }}'
        st: false
        mt_region_primary: '{{ mt_region_primary }}'
        mt_env: '{{ mt_env }}'

nginx_micros_appcentral_feeder:
  file.managed:
    - name: {{ micros_conf_dir }}/micros_appcentral.conf
    - source: salt://nginx/microservices/templates/mt.jinja
    - user: {{ user }}
    - group: {{ group }}
    - mode: 664
    - template: jinja
    - defaults:
        path: '/appcentral'
        provider: '{{ provider }}'
        vanity_name: '{{ vanity_name }}'
        pod_name: '{{ pod_name }}'
        st: false
        mt_region_primary: '{{ mt_region_primary }}'
        mt_env: '{{ mt_env }}'

nginx_micros_sms_api_gateway:
  file.managed:
    - name: {{ micros_conf_dir }}/micros_sms_api.conf
    - source: salt://nginx/microservices/templates/mt.jinja
    - user: {{ user }}
    - group: {{ group }}
    - mode: 664
    - template: jinja
    - defaults:
        path: '~ ^/sms/(.*)'
        provider: '{{ provider }}'
        vanity_name: '{{ vanity_name }}'
        pod_name: '{{ pod_name }}'
        st: false
        api: true
        api_gateway: '{{ sms_api_gateway }}'
        api_path: '/internal/$1$is_args$args'
        mt_env: '{{ mt_env }}'
        pod_eid: '{{ pod_eid }}'

nginx_micros_federation:
  file.managed:
    - name: {{ micros_conf_dir }}/micros_federation.conf
    - source: salt://nginx/microservices/templates/mt.jinja
    - user: {{ user }}
    - group: {{ group }}
    - mode: 664
    - template: jinja
    - defaults:
        path: '/wechatgateway'
        provider: '{{ provider }}'
        vanity_name: '{{ vanity_name }}'
        pod_name: '{{ pod_name }}'
        st: false
        mt_env: '{{ mt_env }}'
        custom_service: '{{ federation_gw }}'
        custom_headers:
          Origin: '$http_origin'

nginx_micros_federation_append:
  file.append:
    - name: {{ micros_conf_dir }}/micros_federation.conf
    - source: salt://nginx/microservices/templates/mt.jinja
    - template: jinja
    - defaults:
        path: '/wechat'
        provider: '{{ provider }}'
        vanity_name: '{{ vanity_name }}'
        pod_name: '{{ pod_name }}'
        st: false
        mt_env: '{{ mt_env }}'
        custom_service: '{{ federation_gw }}'
        custom_headers:
          Origin: '$http_origin'
    - watch:
      - nginx_micros_federation

# Media Export Service
nginx_micros_mes:
  file.managed:
    - name: {{ micros_conf_dir }}/micros_mes.conf
    - source: salt://nginx/microservices/templates/mt.jinja
    - user: {{ user }}
    - group: {{ group }}
    - mode: 664
    - template: jinja
    - defaults:
        path: '/ce/mes'
        provider: '{{ provider }}'
        vanity_name: '{{ vanity_name }}'
        pod_name: '{{ pod_name }}'
        st: false
        mt_region_primary: '{{ mt_region_primary }}'
        mt_env: '{{ mt_env }}'
        mtlb_subdomain: '{{ mtlb_subdomain }}'

# Profile manager service
nginx_micros_profile_manager:
  file.managed:
    - name: {{ micros_conf_dir }}/micros_profile_manager.conf
    - source: salt://nginx/microservices/templates/mt.jinja
    - user: {{ user }}
    - group: {{ group }}
    - mode: 664
    - template: jinja
    - defaults:
        path: '/profile-manager'
        provider: '{{ provider }}'
        vanity_name: '{{ vanity_name }}'
        pod_name: '{{ pod_name }}'
        st: false
        mt_region_primary: '{{ mt_region_primary }}'
        mt_env: '{{ mt_env }}'

# Connect service
nginx_micros_connect_service:
  file.managed:
    - name: {{ micros_conf_dir }}/micros_connect_service.conf
    - source: salt://nginx/microservices/templates/mt.jinja
    - user: {{ user }}
    - group: {{ group }}
    - mode: 664
    - template: jinja
    - defaults:
        path: '/connect-service'
        provider: '{{ provider }}'
        vanity_name: '{{ vanity_name }}'
        pod_name: '{{ pod_name }}'
        st: false
        mt_region_primary: '{{ mt_region_primary }}'
        mt_env: '{{ mt_env }}'

# universal webhook
nginx_micros_universal_webhook:
  file.managed:
    - name: {{ micros_conf_dir }}/micros_universal_webhook.conf
    - source: salt://nginx/microservices/templates/mt.jinja
    - user: {{ user }}
    - group: {{ group }}
    - mode: 664
    - template: jinja
    - defaults:
        path: '/universal-webhook'
        provider: '{{ provider }}'
        vanity_name: '{{ vanity_name }}'
        pod_name: '{{ pod_name }}'
        st: false
        mt_region_primary: '{{ mt_region_primary }}'
        mt_env: '{{ mt_env }}'
        mtlb_subdomain: '{{ mtlb_subdomain }}'
        pod_eid: '{{ pod_eid }}'

# secure events
nginx_micros_secure_events:
  file.managed:
    - name: {{ micros_conf_dir }}/micros_secure_events.conf
    - source: salt://nginx/microservices/templates/mt.jinja
    - user: {{ user }}
    - group: {{ group }}
    - mode: 664
    - template: jinja
    - defaults:
        path: '/secure-events'
        provider: '{{ provider }}'
        vanity_name: '{{ vanity_name }}'
        pod_name: '{{ pod_name }}'
        st: false
        mt_region_primary: '{{ mt_region_primary }}'
        mt_env: '{{ mt_env }}'
        mtlb_subdomain: '{{ mtlb_subdomain }}'
        pod_eid: '{{ pod_eid }}'

# Startpage GCP proxy
nginx_micros_apps:
  file.managed:
    - name: {{ micros_conf_dir }}/micros_apps.conf
    - source: salt://nginx/microservices/templates/mt.jinja
    - user: {{ user }}
    - group: {{ group }}
    - mode: 664
    - template: jinja
    - defaults:
        path: '/apps'
        provider: '{{ provider }}'
        vanity_name: '{{ vanity_name }}'
        pod_name: '{{ pod_name }}'
        st: false
        mt_region_primary: '{{ mt_region_primary }}'
        mt_env: '{{ mt_env }}'
        pod_eid: '{{ pod_eid }}'
        custom_service: 'https://{{ gcp_kong_domain_map['kong_int'][mt_region_primary] }}'
        custom_headers:
          X-Symphony-Vanity: '$http_host'

nginx_micros_startpage:
  file.managed:
    - name: {{ micros_conf_dir }}/micros_startpage.conf
    - source: salt://nginx/microservices/templates/mt.jinja
    - user: {{ user }}
    - group: {{ group }}
    - mode: 664
    - template: jinja
    - defaults:
        path: '/startpage'
        provider: '{{ provider }}'
        vanity_name: '{{ vanity_name }}'
        pod_name: '{{ pod_name }}'
        st: false
        mt_region_primary: '{{ mt_region_primary }}'
        mt_env: '{{ mt_env }}'
        pod_eid: '{{ pod_eid }}'
        custom_service: 'https://{{ gcp_kong_domain_map['kong_int'][mt_region_primary] }}'
        custom_headers:
          X-Symphony-Vanity: '$http_host'

nginx_micros_statics:
  file.managed:
    - name: {{ micros_conf_dir }}/micros_statics.conf
    - source: salt://nginx/microservices/templates/mt.jinja
    - user: {{ user }}
    - group: {{ group }}
    - mode: 664
    - template: jinja
    - defaults:
        path: '/statics'
        provider: '{{ provider }}'
        vanity_name: '{{ vanity_name }}'
        pod_name: '{{ pod_name }}'
        st: false
        mt_region_primary: '{{ mt_region_primary }}'
        mt_env: '{{ mt_env }}'
        pod_eid: '{{ pod_eid }}'
        custom_service: 'https://{{ gcp_kong_domain_map['kong_int'][mt_region_primary] }}'
        custom_headers:
          X-Symphony-Vanity: '$http_host'
        mt_cache_statics: {{ mt_cache_statics }}

# finref aka fintags
nginx_micros_finref:
  file.managed:
    - name: {{ micros_conf_dir }}/micros_finref.conf
    - source: salt://nginx/microservices/templates/mt.jinja
    - user: {{ user }}
    - group: {{ group }}
    - mode: 664
    - template: jinja
    - defaults:
        path: '/finref'
        provider: '{{ provider }}'
        vanity_name: '{{ vanity_name }}'
        pod_name: '{{ pod_name }}'
        st: false
        mt_region_primary: '{{ mt_region_primary }}'
        mt_env: '{{ mt_env }}'
        mtlb_subdomain: '{{ mtlb_subdomain }}'
        pod_eid: '{{ pod_eid }}'
        custom_service: 'https://{{ gcp_kong_domain_map['kong_int'][mt_region_primary] }}'
        custom_headers:
          X-Symphony-Vanity: '$http_host'

# zoom GCP proxy
nginx_micros_zoom:
  file.managed:
    - name: {{ micros_conf_dir }}/micros_zoom.conf
    - source: salt://nginx/microservices/templates/mt.jinja
    - user: {{ user }}
    - group: {{ group }}
    - mode: 664
    - template: jinja
    - defaults:
        path: '/zoom'
        provider: '{{ provider }}'
        vanity_name: '{{ vanity_name }}'
        pod_name: '{{ pod_name }}'
        st: false
        mt_region_primary: '{{ mt_region_primary }}'
        mt_env: '{{ mt_env }}'
        pod_eid: '{{ pod_eid }}'
        custom_service: 'https://{{ gcp_kong_domain_map['kong_int'][mt_region_primary] }}'
        custom_headers:
          X-Symphony-Vanity: '$http_host'

# teams GCP proxy
nginx_micros_teams:
  file.managed:
    - name: {{ micros_conf_dir }}/micros_teams.conf
    - source: salt://nginx/microservices/templates/mt.jinja
    - user: {{ user }}
    - group: {{ group }}
    - mode: 664
    - template: jinja
    - defaults:
        path: '/teams'
        provider: '{{ provider }}'
        vanity_name: '{{ vanity_name }}'
        pod_name: '{{ pod_name }}'
        st: false
        mt_region_primary: '{{ mt_region_primary }}'
        mt_env: '{{ mt_env }}'
        pod_eid: '{{ pod_eid }}'
        custom_service: 'https://{{ gcp_kong_domain_map['kong_int'][mt_region_primary] }}'
        custom_headers:
          X-Symphony-Vanity: '$http_host'

# ATv2 GCP proxy
nginx_micros_at:
  file.managed:
    - name: {{ micros_conf_dir }}/micros_at.conf
    - source: salt://nginx/microservices/templates/mt.jinja
    - user: {{ user }}
    - group: {{ group }}
    - mode: 664
    - template: jinja
    - defaults:
        path: '/at2'
        provider: '{{ provider }}'
        vanity_name: '{{ vanity_name }}'
        pod_name: '{{ pod_name }}'
        st: false
        mt_region_primary: '{{ mt_region_primary }}'
        mt_env: '{{ mt_env }}'
        pod_eid: '{{ pod_eid }}'
        custom_service: 'https://{{ gcp_kong_domain_map['kong_int'][mt_region_primary] }}'
        custom_headers:
          X-Symphony-Vanity: '$http_host'