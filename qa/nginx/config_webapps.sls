{% from 'common/env_vars.sls' import env,hostname,domain,stype,
                                     pod_name,pod_defaults,pod_config,
                                     cloud_provider, storage_key_base64, storage_key_md5 %}

{% set use_vault = salt['pillar.get'](pod_defaults + ':vault:enable:nginx', False) %}
{% from 'nginx/inc.sls' import user,group,conf_dir,logs_dir,nginx_root_conf_dir,
                               certs_dir,certs,cert,webapps_conf_dir,micros_conf_dir,
                               vanity_name,vanity_name_cert,vanity_name_key,
                               redirect_ssl_url,client_max_body_size,
                               default_ib_remediation_host,default_agent_api_host,
                               remediation_host,agent_api_host,
                               firehose_host,configurator_host,integration_host,
                               sftphost,global_avatar,
                               cep,cep_whitelist_enable,cep_whitelist,
                               nameserver,enable_cloud_watch_limit,
                               admin_whitelist,admin_whitelist_enable,enable_xframe,
                               healthcheck_whitelist,healthcheck_whitelist_enable,
                               allowed_domains,thirdparty_allowed_domains,host_ip,
                               report_a_problem__url,nginx_admin_console_auth_request_enabled,
                               legacy_integration_bridge_enabled,
                               admin_console_startpage_redirect_enabled,
                               login_page_startpage_redirect_enabled,
                               embed_startpage_redirect_enabled,
                               zone_all_rate_limit, zone_all_burst_limit, keepalive_timeout,
                               limit_req_key, download_attachment_limit_conn,
                               mt_region_primary, mtlb_subdomain,
                               mt_cache_statics %}

{% from 'dlp-api/inc.sls' import dlp_service_port, dlp_rpm %}

{% set pod_url = vanity_name + '.' + domain %}

{# this is NOT a full list of webapps - it is only the list of webapps
 # currently eligible to be a Micro-Service
 #
 # these are the only webapps that will have their own Nginx config file
 # under /etc/nginx/webapps/*
 #}

{% set webapps_list = [
                  {'name': 'appstore',                'disable_for_cep': False},
                  {'name': 'cloud-log-harvester',     'disable_for_cep': False},
                  {'name': 'container-manager',       'disable_for_cep': False},
                  {'name': 'datafeed',                'disable_for_cep': False},
                  {'name': 'dataquery',               'disable_for_cep': False},
                  {'name': 'disclaimer',              'disable_for_cep': False},
                  {'name': 'dlp',                     'disable_for_cep': False},
                  {'name': 'efmanager',               'disable_for_cep': False},
                  {'name': 'esquery',                 'disable_for_cep': False},
                  {'name': 'index',                   'disable_for_cep': False},
                  {'name': 'infobarrier',             'disable_for_cep': False},
                  {'name': 'ingestor',                'disable_for_cep': False},
                  {'name': 'keyauth',                 'disable_for_cep': False},
                  {'name': 'keystore',                'disable_for_cep': False},
                  {'name': 'maestro',                 'disable_for_cep': False},
                  {'name': 'messageprocessor',        'disable_for_cep': False},
                  {'name': 'pod',                     'disable_for_cep': False},
                  {'name': 'presence',                'disable_for_cep': False},
                  {'name': 'profanityfilter',         'disable_for_cep': False},
                  {'name': 'pubnub',                  'disable_for_cep': False},
                  {'name': 'relay',                   'disable_for_cep': False},
                  {'name': 'retention',               'disable_for_cep': False},
                  {'name': 'search',                  'disable_for_cep': False},
                  {'name': 'service',                 'disable_for_cep': False},
                  {'name': 'sessionauth',             'disable_for_cep': False},
                  {'name': 'settings-web',            'disable_for_cep': False},
                  {'name': 'support',                 'disable_for_cep': False},
                  {'name': 'usersearch',              'disable_for_cep': False}
                 ]
%}

{% if stype == 'nginx' or 'nginx' in stype %}

include:
{% if use_vault %}
  - nginx.config_webapps_certs_vault
{% else %}
  - nginx.config_webapps_certs
{% endif %}

nginx_default_conf:
  file.absent:
    - name: {{ conf_dir }}/default.conf

nginx_redirect_ssl:
  file.managed:
    - name: /usr/share/nginx/html/index.html
    - source: salt://nginx/files/nginx_index.jinja
    - template: jinja
    - defaults:
        redirect_url: {{ redirect_ssl_url }}
        cloud_provider: {{ cloud_provider }}

nginx_tomcat_proxy_conf:
  file.managed:
    - name: {{ conf_dir }}/tomcat_proxy.conf
    - source: salt://nginx/files/nginx_tomcat_proxy.jinja
    - user: {{ user }}
    - group: {{ group }}
    - mode: 0440
    - template: jinja
    - defaults:
        hostname: {{ hostname }}
        domain: {{ domain }}
        pod_url: {{ pod_url }}
        vanity_name: {{ vanity_name }}
        vanity_name_cert: {{ certs_dir }}/{{ vanity_name_cert }}
        vanity_name_key:  {{ certs_dir }}/{{ vanity_name_key }}
        client_max_body_size: {{ client_max_body_size }}
        configurator_host: {{ configurator_host }}
        integration_host: {{ integration_host }}
        sftphost: {{ sftphost }}
        default_ib_remediation_host: {{ default_ib_remediation_host }}
        default_agent_api_host: {{ default_agent_api_host }}
        firehose_host: {{ firehose_host }}
        remediation_host: {{ remediation_host }}
        agent_api_host: {{ agent_api_host }}
        global_avatar: {{ global_avatar }}
        storage_key_base64: {{ storage_key_base64 }}
        storage_key_md5: {{ storage_key_md5 }}
        cep: {{ cep }}
        cep_whitelist_enable: {{ cep_whitelist_enable }}
        cep_whitelist: {{ cep_whitelist }}
        admin_whitelist: {{ admin_whitelist }}
        admin_whitelist_enable: {{ admin_whitelist_enable }}
        healthcheck_whitelist: {{ healthcheck_whitelist }}
        healthcheck_whitelist_enable: {{ healthcheck_whitelist_enable }}
        allowed_domains: {{ allowed_domains }}
        cors_domains: {{ allowed_domains + thirdparty_allowed_domains }}
        nameserver: {{ nameserver }}
        enable_xframe: {{ enable_xframe }}
        host_ip: {{ host_ip }}
        zone_all_rate_limit: {{ zone_all_rate_limit }}
        zone_all_burst_limit: {{ zone_all_burst_limit }}
        limit_req_key: {{ limit_req_key }}
        download_attachment_limit_conn: {{ download_attachment_limit_conn }}
        keepalive_timeout: {{ keepalive_timeout }}
        report_a_problem__url: {{ report_a_problem__url }}
        nginx_admin_console_auth_request_enabled: {{ nginx_admin_console_auth_request_enabled }}
        legacy_integration_bridge_enabled: {{ legacy_integration_bridge_enabled }}
        admin_console_startpage_redirect_enabled: {{ admin_console_startpage_redirect_enabled }}
        login_page_startpage_redirect_enabled: {{ login_page_startpage_redirect_enabled }}
        embed_startpage_redirect_enabled: {{ embed_startpage_redirect_enabled }}
        mt_region_primary: {{ mt_region_primary }}
        mtlb_subdomain: {{ mtlb_subdomain | default('mtlb') }}
        mt_cache_statics: {{ mt_cache_statics }}
        pod_name: {{ pod_name }}
        env: {{ env }}

nginx_conf:
  file.managed:
    - name: /etc/nginx/nginx.conf
    - source: salt://nginx/files/nginx_default_config.jinja
    - user: {{ user }}
    - group: {{ group }}
    - mode: 0440
    - template: jinja
    - defaults:
        pod_name: {{ pod_name }}
        cloud_provider: {{ cloud_provider }}

{#
Endpoint overriding management, from pod_config:
endpoint_overrides:
    startpage:                                // name, reason, goal
      endpoint: /client-bff/index.html        // URL to override
      redirect_code: 301                      // HTTP code
      redirect_url: /apps/client2?$args       // Redirection
#}

{% set endpoint_overrides_list = salt['pillar.get'](pod_defaults + ':endpoint_overrides', {}) %}
{% set endpoint_overrides_list = salt['pillar.get'](pod_config + ':endpoint_overrides', endpoint_overrides_list) %}

nginx_overrides:
  file.managed:
    - name: {{ nginx_root_conf_dir }}/overrides.conf
    - source: salt://nginx/files/nginx_overrides.jinja
    - user: {{ user }}
    - group: {{ group }}
    - mode: 664
    - template: jinja
    - defaults:
        overrides_configuration: {{ endpoint_overrides_list }}

nginx_webapps_clean_configs:
  cmd.run:
    - name: rm -f {{ webapps_conf_dir }}/webapp_*.conf

{# for each webapp in the webapps list, we create an NGINX config file under /etc/nginx/webapps #}
{% for webapp in webapps_list %}
{% set webapp_name = webapp['name'] %}
{% set disable_for_cep = webapp['disable_for_cep'] %}
{% set service_name = '' %}
{% set service_url = '' %}

{# default timeouts #}
{% if webapp_name == 'dataquery' %}
{% set proxy_read_timeout = '43200s' %}
{% elif webapp_name == 'retention' %}
{% set proxy_read_timeout = '1800s' %}
{% else %}
{% set proxy_read_timeout = '' %}
{% endif %}

{#--- webapp section ---#}
nginx_tomcat_proxy_conf_start_webapp_{{ webapp_name }}:
  cmd.run:
    - name: echo "nginx tomcat proxy conf for webapp:"" {{ webapp_name }}"

{% if webapp_name != 'dlp' %}
nginx_tomcat_proxy_conf_webapp_{{ webapp_name }}:
  file.managed:
    - name: {{ webapps_conf_dir }}/webapp_{{ webapp_name }}.conf
    - source: salt://nginx/files/nginx_tomcat_proxy_webapp.jinja
    - user: nginx
    - group: nginx
    - mode: 664
    - template: jinja
    - defaults:
        webapp_name: '{{ webapp_name }}'
        vanity_name: '{{ vanity_name }}'
        hostname: '{{ hostname }}'
        cep: {{ cep }}
        disable_for_cep: {{ disable_for_cep }}
        proxy_read_timeout: '{{ proxy_read_timeout }}'
        enable_cloud_watch_limit: {{ enable_cloud_watch_limit }}
{% elif dlp_rpm == true %}
nginx_dlp_conf:
  file.managed:
    - name: {{ webapps_conf_dir }}/webapp_{{ webapp_name }}.conf
    - source: salt://nginx/files/nginx_dlp_conf.jinja
    - user: {{ user }}
    - group: {{ group }}
    - mode: 0440
    - template: jinja
    - defaults:
        service_port: {{ dlp_service_port }}
        cep: {{ cep }}
        disable_for_cep: {{ disable_for_cep }}

{% endif %}

{% endfor %}
{% endif %}  {# if stype #}
