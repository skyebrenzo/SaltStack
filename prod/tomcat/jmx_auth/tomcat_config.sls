{% from 'common/env_vars.sls' import env,hostname,domain,client_short,pod_defaults,pod_config,zk_quorum,stype,
                                     pod_name, cloud_provider,storage_cloud_provider,email_cloud_provider,
                                     hazelcast_cloud_provider,dao_storage,allinone_ha,hostname_prefix,pod_name %}
{% from 'tomcat/inc.sls' import tomcat_systemd_limit_nproc,webapps_list,webclients_list,
                                rpm_install_webapps,rpm_install_webclients,
                                rpm_webapp_prefix,rpm_webclient_prefix %}
{% from 'common/provider_vmargs.sls'                    import provider_vmargs %}
{% from 'hazelcast/inc.sls'                             import hazelcasts,hazelcast_xml_files,hazelcast_license_key %}
{% from 'infra/security/assets/inc.sls'                 import security_apps_dir %}
{% from 'infra/security/assets/services/tomcat/inc.sls' import truststore_pw, keystore_pw %}

{% set user = 'tomcat' %}
{% set group = 'tomcat' %}

{% set create_tomcat_instance = '/opt/tomcat/bin/create-tomcat.sh' %}
{% set tomcat_install_dir = '/opt/tomcat' %}
{% set app_install_dir = '/data/tomcat' %}

{% set tomcat_log_dir = '/data/tomcat/logs' %}

# ==========================================================
# Certs & Keystores
# ==========================================================
include:
  - infra.security.assets.inc


# ==========================================================
# Certs & Keystores - API
# ==========================================================
{% set pod_domain_specific_keystore_password    = salt['pillar.get'](pod_config + ':pod_domain_specific_keystore_password','') %}
{% set pod_ssl_alias            = salt['pillar.get'](pod_config + ':pod_ssl_alias','') %}
{% set enable_domain_specific_cert = salt['pillar.get'](pod_config + ':enable_domain_specific_cert', False) %}
{% set blank_keystore    = '/data/tomcat/certs/blank.keystore' %}
{% set blank_keystore_pw = salt['pillar.get'](pod_defaults + ':blank_keystore_password') %}
{% set tomcat_truststore    = '/data/tomcat/certs/tomcat.truststore' %}

{% set prod_wildcard_cert_pw =  salt['pillar.get'](pod_defaults + ':prod_wildcard_cert_pw') %}

{% set api_keystore             = salt['pillar.get'](pod_config + ':api_keystore') %}
{% set api_keystore_password    = salt['pillar.get'](pod_config + ':api_keystore_password',pod_domain_specific_keystore_password) %}
{% set api_key_alias            = salt['pillar.get'](pod_config + ':api_key_alias','') %}
{% set customer_api_domain_cert = salt['pillar.get'](pod_config + ':enable_customer_api_domain_cert', False) %}
{% set api_client_keystore_dir  = 'clients/tomcat/apibridge/' %}



{% set vanity_name = salt['pillar.get'](pod_config + ':vanity_name') %}

# ==========================================================
# Agent Settings
#
# AWS - Agent API ELB tend to use port forwarding - to work,
# the agent urls should then point to 443 and then the ELB will
# forward to 8444; so a sensible  default is removing the port
# so that the url uses 443
#
# GCP - Agent API ELBs cannot do port forwarding - and must use
# 8444 - so the URLS must reflect that port
# ==========================================================
# provide defaults
{% if cloud_provider == 'aws' %}
    {% set session_auth_url    = "https://"+vanity_name+"-api.symphony.com/sessionauth" %}
    {% set keymanager_auth_url = "https://"+vanity_name+"-api.symphony.com/keyauth" %}
{% else %}
    {% set session_auth_url    = "https://"+vanity_name+"-api.symphony.com:8444/sessionauth" %}
    {% set keymanager_auth_url = "https://"+vanity_name+"-api.symphony.com:8444/keyauth" %}
{% endif %}

# set pod overrides
{% set session_auth_url        = salt['pillar.get'](pod_config + ':session_auth_url',session_auth_url) %}
{% set keymanager_auth_url     = salt['pillar.get'](pod_config + ':keymanager_auth_url',keymanager_auth_url) %}

{% set enable_allowed_domains  = salt['pillar.get'](pod_config + ':enable_allowed_domains', True) %}
{% set allowed_domains_list    = salt['pillar.get'](pod_config + ':allowed_domains') %}
{% if allowed_domains_list is not defined or allowed_domains_list == '' %}
    {% set allowed_domains_list = salt['pillar.get'](pod_defaults + ':allowed_domains') %}
{% endif %}

{% if allowed_domains_list is not defined or allowed_domains_list == '' %}
    {% set allowed_domains = 'symphony.com' %}
{% else %}
    {% set allowed_domains = allowed_domains_list|join(',') %}
{% endif %}


{% set memory_opts_multi_med    = '-Xss256k -Xms512m -Xmx1024m -XX:MaxPermSize=256m' %}
{% set memory_opts_single_large = '-Xms5048m -Xmx5048m -XX:MaxPermSize=256m' %}
{% set memory_opts_single_large = salt['pillar.get'](pod_config + ':tomcat_heap_opts', memory_opts_single_large) %}
{% set memory_opts              = memory_opts_multi_med %}

{% if env == 'deathstar' or env == 'hyperdrive' %}
    {% set memory_opts_single_large = memory_opts_multi_med %}
{% endif %}

{% set max_threads_med          = '1000' %}
{% set max_threads_single_large = '3000' %}
{% set max_threads              = max_threads_med %}


{% set disable_ib = salt['pillar.get'](pod_config + ':disable_ib', False) %}
{% set kafka_ingestion_first = salt['pillar.get'](pod_config + ':kafka_ingestion_first', 'true') %}

{% if env == 'dev' %}
    {% set remote_debug = salt['grains.get']('remote_debug', True) %}
{% else %}
    {% set remote_debug = salt['grains.get']('remote_debug', False) %}
{% endif %}

{% if env == 'prod' or env == 'uat' %}
    {% set log_level = salt['pillar.get'](pod_config + ':sbe_log_level', 'INFO') %}
{% else %}
    {% set log_level = salt['pillar.get'](pod_config + ':sbe_log_level', 'DEBUG') %}
{% endif %}

{% set hz_client_only = salt['pillar.get'](pod_config + ':hz_client_only') %}
{% if hz_client_only is not defined or hz_client_only == '' %}
    {% set hz_client_only = salt['grains.get']('hz_client_only', False) %}
{% endif %}

# -------------------------------------------------------------------
# we need hz_server to only be true when the grain is set...
# turn off the pillar value
# {% set hz_server = salt['pillar.get'](pod_config + ':hz_server') %}
# -------------------------------------------------------------------
{% if hz_server is not defined or hz_server == '' %}
    {% set hz_server = salt['grains.get']('hz_server', False) %}
{% endif %}

{% if hz_server == True or hz_client_only == True %}
    {% set memory_opts_single_large = '-Xms10240m -Xmx10240m -XX:MaxPermSize=256m' %}
{% endif %}

{% if hz_server == False and  hz_client_only == True %}
    {% set memory_opts_single_large = salt['pillar.get'](pod_config + ':tomcat_heap_hz_client', memory_opts_single_large) %}
{% endif %}

{% if hz_server == True and  hz_client_only == True %}
    {% set memory_opts_single_large = salt['pillar.get'](pod_config + ':tomcat_heap_hz_server', memory_opts_single_large) %}
{% endif %}

{% if cloud_provider == 'docker' %}
    {% set memory_opts_single_large = '-Xms512m -Xmx512m -XX:MaxPermSize=256m' %}
{% endif %}

tomcat_config_echo1:
  cmd.run:
    - name: echo 'memory_opts_single_large' {{ memory_opts_single_large }}

tomcat_config_echo2:
  cmd.run:
    - name: echo 'memory_opts' {{ memory_opts }}

{% set mock_directory = salt['pillar.get'](pod_config + ':mock_directory', False) %}

{% set allow_ssh_from_jenkins = salt['pillar.get'](pod_config + ':allow_ssh_from_jenkins') %}
{% if allow_ssh_from_jenkins is not defined or allow_ssh_from_jenkins == '' %}
    {% set allow_ssh_from_jenkins = salt['pillar.get'](pod_defaults + ':allow_ssh_from_jenkins', False) %}
{% endif %}

{% set enable_xpod_healthcheck = False %}
{% set xpod_client = salt['grains.get']('xpod_client', False) %}
{% if ( stype == 'xpod' or 'xpod' in stype ) and xpod_client %}
    {% set enable_xpod_healthcheck = True %}
{% endif %}

{% set enable_agent = False %}
{% if allinone_ha %}
    {% set default_ib_remediation_host = salt['grains.get']('default_ib_remediation_host', hostname_prefix + "-aha2." + domain) -%}
    {% set default_agent_api_host      = salt['grains.get']('default_ib_remediation_host', hostname_prefix + "-aha2." + domain) -%}
{% else %}
    {% set default_ib_remediation_host = "127.0.0.1" -%}
    {% set default_agent_api_host      = "127.0.0.1" -%}
{% endif %}

{% set remediation_host            = salt ['pillar.get'](pod_config   + ':remediation_host', default_ib_remediation_host) -%}
{% set agent_api_host              = salt ['pillar.get'](pod_config   + ':remediation_host', default_agent_api_host) -%}
{% set localhostname               = salt['grains.get']('localhost') %}
{% if agent_api_host == localhostname %}
    {% set enable_agent = True %}
{% endif %}

{% set keymanager_max_connections = salt['pillar.get'](pod_config + ':keymanager_max_connections') %}

{% set enable_tomcat_oom_heap_dump = salt['pillar.get'](pod_defaults + ':enable_tomcat_oom_heap_dump', False) %}
{% set enable_tomcat_oom_heap_dump = salt['pillar.get'](pod_config + ':enable_tomcat_oom_heap_dump', enable_tomcat_oom_heap_dump) %}

{% set tomcat_oom_heap_dump_path = salt['pillar.get'](pod_defaults + ':tomcat_oom_heap_dump_path', '/data/tomcat/logs') %}
{% set tomcat_oom_heap_dump_path = salt['pillar.get'](pod_config + ':tomcat_oom_heap_dump_path', tomcat_oom_heap_dump_path) %}

{% set skip_xpod_streams_on_rekey = salt['pillar.get'](pod_defaults + ':skip_xpod_streams_on_rekey', True) %}
{% set skip_xpod_streams_on_rekey = salt['pillar.get'](pod_config + ':skip_xpod_streams_on_rekey', skip_xpod_streams_on_rekey) %}

{% set appMetrics_activeLevel = salt['pillar.get'](pod_defaults + ':appMetrics_activeLevel', '1') %}
{% set appMetrics_activeLevel = salt['pillar.get'](pod_config + ':appMetrics_activeLevel', appMetrics_activeLevel) %}

{% set appMetrics_reportInterval = salt['pillar.get'](pod_defaults + ':appMetrics_reportInterval', '10000') %}
{% set appMetrics_reportInterval = salt['pillar.get'](pod_config + ':appMetrics_reportInterval', appMetrics_reportInterval) %}

{% set appMetrics_reporterTypes = salt['pillar.get'](pod_defaults + ':appMetrics_reporterTypes', 'Jmx') %}
{% set appMetrics_reporterTypes = salt['pillar.get'](pod_config + ':appMetrics_reporterTypes', appMetrics_reporterTypes) %}

{% if cloud_provider == 'gce' %}
    {% set hazelcast_clientConfigFileName = 'hazelcast-tcp-client.xml'  %}
    {% set hazelcast_serverConfigFileName = 'hazelcast-tcp.xml'  %}
{% else %}
    {% set hazelcast_clientConfigFileName = 'hazelcast-aws-client.xml'  %}
    {% set hazelcast_serverConfigFileName = 'hazelcast-aws.xml'  %}
{% endif %}


{% if ( stype == 'tomcat' or 'tomcat' in stype ) or ( stype == 'mt-hazelcast' or 'mt-hazelcast' in stype ) %} #{ stype check

{% set java_home = '/usr/java/jdk1.8.0_73' %}

jmx_backup_for_rollback_1:
  file.managed:
    - name: /data/tomcat/config/environment.sh.bak
    - source: /data/tomcat/config/environment.sh
    - group: 'root'
jmx_backup_for_rollback_2:
  file.managed:
    - name: /data/tomcat/certs/blank.keystore.bak
    - source: /data/tomcat/certs/blank.keystore
    - group: 'root'
chains_certs_private_key_1:
  cmd.run:
    - name: cat /data/nginx/certs/{{ pod_name }}-public-chain.pem > /data/tomcat/certs/{{ pod_name }}-all.pem
    - runas: "root"
chains_certs_private_key_2:
  cmd.run:
    - name: cat /data/nginx/certs/{{ pod_name }}-private.pem >> /data/tomcat/certs/{{ pod_name }}-all.pem
    - runas: "root"
export_certs_private_pkcs12:
  cmd.run:
    - name: cd /data/tomcat/certs ; openssl pkcs12 -export -out {{ pod_name }}-all.pkcs12 -in {{ pod_name }}-all.pem -password pass:'blankkeystorepassword'
    - runas: "root"
import_certs_tomcat_keystore:
  cmd.run:
    - name: cd /data/tomcat/certs ; {{ java_home }}/jre/bin/keytool -importkeystore -srckeystore {{ pod_name }}-all.pkcs12 -srcstorepass 'blankkeystorepassword' -srcstoretype PKCS12 -destkeystore blank.keystore -deststorepass 'blankkeystorepassword' -deststoretype JKS
    - runas: "root"
access_file_template:
  file.managed:
    - name: /data/tomcat/config/jmxremote.access
    - source: {{ java_home }}/jre/lib/management/jmxremote.access
    - user: 'tomcat'
    - group: 'tomcat'
password_file_template:
  file.managed:
    - name: /data/tomcat/config/jmxremote.password
    - source: {{ java_home }}/jre/lib/management/jmxremote.password.template
    - user: 'root'
    - group: 'root'
monitor_role_add:
  cmd.run:
    - name: echo 'monitorRole MONIITOR_ROLE_PASS' >> /data/tomcat/config/jmxremote.password
    - runas: "root"
control_role_add:
  cmd.run:
    - name: echo 'controlRole CONTROL_ROLE_PASS' >> /data/tomcat/config/jmxremote.password
    - runas: "root"
password_file_permission:
  file.managed:
    - name: /data/tomcat/config/jmxremote.password
    - user: 'tomcat'
    - group: 'tomcat'
    - mode: 400

{% set catalina_base = tomcat_install_dir %}
{% set data_base = app_install_dir %}
{% set jmx_ssl = True %}

tomcat_app_env:
  file.managed:
    - name: {{ app_install_dir }}/config/environment.sh
    - source: salt://tomcat/files/environment.jinja
    - template: jinja
    - user: {{ user }}
    - group: {{ group }}
    - mode: 640
    - defaults:
        hostname: {{ hostname }}
        domain: {{ domain }}
        enable_allowed_domains: {{ enable_allowed_domains }}
        allowed_domains: {{ allowed_domains }}
        catalina_base: {{ catalina_base }}
        data_base: {{ data_base }}
        truststore_pw: {{ truststore_pw }}
        keystore_pw: {{ blank_keystore_pw }}
        prod_wildcard_cert_pw: {{ prod_wildcard_cert_pw }}
        memory_opts: {{ memory_opts_single_large }}
        max_threads: {{ max_threads_single_large }}
        http_port: 8080
        https_port: 8443
        ajp_port: 8009
        command_port: 8005
        log4j2_conf: '/data/tomcat/config/log4j2.xml'
        remote_debug: {{ remote_debug }}
        client_short: {{ client_short }}
        disable_ib: {{ disable_ib }}
        hz_client_only: {{ hz_client_only }}
        hz_server: {{ hz_server }}
        mock_directory: {{ mock_directory }}
        provider_vmargs: {{ provider_vmargs }}
        vanity_name: {{vanity_name}}
        session_auth_url: {{session_auth_url}}
        keymanager_auth_url: {{keymanager_auth_url}}
        env: {{ env }}
        cloud_provider: {{ cloud_provider }}
        enable_xpod_healthcheck: {{ enable_xpod_healthcheck }}
        storage_cloud_provider: {{ storage_cloud_provider }}
        email_cloud_provider: {{ email_cloud_provider }}
        hazelcast_cloud_provider: {{ hazelcast_cloud_provider }}
        keymanager_max_connections: {{ keymanager_max_connections }}
        kafka_ingestion_first: {{ kafka_ingestion_first }}
        enable_tomcat_oom_heap_dump: {{ enable_tomcat_oom_heap_dump }}
        tomcat_oom_heap_dump_path: {{ tomcat_oom_heap_dump_path }}
        api_keystore: {{api_keystore}}
        api_key_alias: {{api_key_alias}}
        api_keystore_password: {{api_keystore_password}}
        customer_api_domain_cert: {{ customer_api_domain_cert }}
        skip_xpod_streams_on_rekey: {{ skip_xpod_streams_on_rekey }}
        dao_storage: {{ dao_storage }}
        appMetrics_activeLevel: {{ appMetrics_activeLevel }}
        appMetrics_reportInterval: {{ appMetrics_reportInterval }}
        appMetrics_reporterTypes: {{ appMetrics_reporterTypes }}
        enable_agent: {{ enable_agent }}
        hazelcast_clientConfigFileName: {{ hazelcast_clientConfigFileName }}
        hazelcast_serverConfigFileName: {{ hazelcast_serverConfigFileName }}
        jmx_ssl: {{ jmx_ssl }}

{% endif %} #} stype check
