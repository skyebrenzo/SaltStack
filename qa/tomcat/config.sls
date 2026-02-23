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

{% set use_vault = salt['pillar.get'](pod_defaults + ':vault:enable:tomcat', False) %}

{% set omitstacktrace = salt['pillar.get'](pod_config + ':omitstacktrace', False) %}

{% set jmx_ssl = False %}

{% set installed_sbe_version = salt['cmd.shell']("rpm -qa | grep symphony-shared-libs | grep -Eo '[0-9]+\.[0-9]+' | head -n1").strip() %}

# ==========================================================
# Certs & Keystores
# ==========================================================
include:
  - infra.security.assets.inc
{% if use_vault %}
  - tomcat.config_certs_vault
{% else %}
  - tomcat.config_certs
{% endif %}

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

# query pod instance type, VPT-3971
{% set pod_instance_type = salt['pillar.get'](pod_config + ':pod_instance_type', '') %}
echo_tomcat_pod_instance_type:
  cmd.run:
    - name: echo 'pod_instance_type' {{ pod_instance_type }}

{% set topology = salt['pillar.get'](pod_config + ':topology') %}
{% set memory_opts = '-Xms5048m -Xmx5048m -XX:MaxPermSize=256m' %}
#set GC variables for 1m, ca1x1 and allinone pods
{% if topology in ['ca_1x1','1m','allinone'] %}
{% set memory_opts = '-XX:+UseG1GC -Xms8g -Xmx8g -XX:MaxPermSize=256m' %}
{% endif %}
#set GC variables for 1m, ca1x1 and allinone pods, and instance type of 16gb ec2 (r5.large, m4.xlarge)
{% if pod_instance_type in ['r5.large','m4.xlarge'] and topology in ['ca_1x1','1m','allinone'] %}
{% set memory_opts = '-XX:+UseG1GC -Xms3g -Xmx3g -XX:MaxPermSize=256m' %}
{% endif %}
 #set GC variables for 3m, ca1x3
{% if topology in ['ca_1x3','3m'] %}
{% set memory_opts = '-XX:+UseG1GC -Xms8g -Xmx8g -XX:MaxPermSize=256m' %}
{% endif %}
#set GC variables for 3m, ca1x3, aha-sm and instance type of 16gb ec2 (r5.large, m4.xlarge)
{% if pod_instance_type in ['r5.large','m4.xlarge'] and topology in ['ca_1x3','3m','aha-sm'] %}
{% set memory_opts = '-XX:+UseG1GC -Xms3g -Xmx3g -XX:MaxPermSize=256m' %}
{% endif %}
{% set memory_opts = salt['pillar.get'](pod_config + ':tomcat_heap_opts', memory_opts) %}

{% if env == 'deathstar' or env == 'hyperdrive' %}
    {% set memory_opts = '-Xss256k -Xms512m -Xmx1024m -XX:MaxPermSize=256m' %}
{% endif %}

{% set max_threads = salt['pillar.get'](pod_defaults + ':tomcat_max_threads', '3000') %}
{% set max_threads = salt['pillar.get'](pod_config + ':tomcat_max_threads', max_threads) %}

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
    {% set memory_opts = '-Xms10240m -Xmx10240m -XX:MaxPermSize=256m' %}
      #set GC variables for 1m, ca1x1
    {% if topology in ['ca_1x1','1m','allinone'] %}
        {% set memory_opts = '-XX:+UseG1GC -Xms8g -Xmx8g -XX:MaxPermSize=256m' %}
    {% endif %}
    #set GC variables for 1m, ca1x1 and instance type of 16gb ec2 (r5.large, m4.xlarge)
    {% if pod_instance_type in ['r5.large','m4.xlarge'] and topology in ['ca_1x1','1m','allinone'] %}
        {% set memory_opts = '-XX:+UseG1GC -Xms3g -Xmx3g -XX:MaxPermSize=256m' %}
    {% endif %}
    #set GC variables for 3m, ca1x3
    {% if topology in ['ca_1x3','3m','aha-sm'] %}
        {% set memory_opts = '-XX:+UseG1GC -Xms8g -Xmx8g -XX:MaxPermSize=256m' %}
    {% endif %}
    #set GC variables for 3m, ca1x3, aha-sm and instance type of 16gb ec2 (r5.large, m4.xlarge)
    {% if pod_instance_type in ['r5.large','m4.xlarge'] and topology in ['ca_1x3','3m','aha-sm'] %}
        {% set memory_opts = '-XX:+UseG1GC -Xms3g -Xmx3g -XX:MaxPermSize=256m' %}
    {% endif %}
{% endif %}

{% if hz_server == False and  hz_client_only == True %}
    #set GC variables for ca_8x5, ca_7x5
    {% if topology in ['ca_8x5', 'ca_7x5'] %}
        {% set memory_opts = '-XX:+UseG1GC -Xms15g -Xmx15g -XX:MaxGCPauseMillis=500 -XX:ParallelGCThreads=8 -XX:ConcGCThreads=2 -XX:MaxPermSize=256m' %}
    {% endif %}
    #set GC variables for jpm3, 33 app nodes
    {% if topology in ['ca_jpm-8x33'] %}
        {% set memory_opts = '-XX:+UseG1GC -Xms10g -Xmx10g -XX:MaxPermSize=256m' %}
    {% endif %}
    {% set memory_opts = salt['pillar.get'](pod_config + ':tomcat_heap_hz_client', memory_opts) %}
{% endif %}

{% if hz_server == True and  hz_client_only == True %}
    {% set memory_opts = salt['pillar.get'](pod_config + ':tomcat_heap_hz_server', memory_opts) %}
{% endif %}

{% if cloud_provider == 'docker' %}
    {% set memory_opts = '-Xms512m -Xmx512m -XX:MaxPermSize=256m' %}
{% endif %}

tomcat_config_echo1:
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

{% set persistence_provider = salt['pillar.get'](pod_defaults + ':persistence_provider', 'hbase') %}
{% set persistence_provider = salt['pillar.get'](pod_config + ':persistence_provider', persistence_provider) %}

{% if cloud_provider == 'gce' %}
    {% set hazelcast_clientConfigFileName = 'hazelcast-tcp-client.xml'  %}
    {% set hazelcast_serverConfigFileName = 'hazelcast-tcp.xml'  %}
{% else %}
    {% set hazelcast_clientConfigFileName = 'hazelcast-aws-client.xml'  %}
    {% set hazelcast_serverConfigFileName = 'hazelcast-aws.xml'  %}
{% endif %}


{% if ( stype == 'tomcat' or 'tomcat' in stype ) or ( stype == 'mt-hazelcast' or 'mt-hazelcast' in stype ) %} #{ stype check
tomcat_config_systemd_service:
  file.managed:
    - name: /etc/systemd/system/tomcat.service
    - source: salt://tomcat/files/tomcat_service.jinja
    - template: jinja
    - user: {{ user }}
    - group: {{ group }}
    - mode: 644
    - defaults:
        tomcat_systemd_limit_nproc: {{ tomcat_systemd_limit_nproc }}

tomcat_config_monitoring_apps:
  file.directory:
    - name: /opt/tomcat/monitoringApps
    - user: tomcat
    - group: tomcat
    - dir_mode: 755

tomcat_config_data_dir:
  file.directory:
    - name: /data/tomcat
    - user: tomcat
    - group: tomcat
    - dir_mode: 755
    - recurse:
      - user
      - group

{# NOTE: tomcat logs dir/files need to be readable by the logstash user -#}
{# TODO: later, tomcat service will be "locked down" and logstash user added to the tomcat group -#}
{#       at that point, we can change tomcat dir/files to remove world read perms -#}
tomcat_config_logs_dir:
  file.directory:
    - name: {{ tomcat_log_dir }}
    - user: tomcat
    - group: tomcat
    - dir_mode: 755
    - file_mode: 644
    - recurse:
      - user
      - group
      - mode

tomcat_config_work_dir:
  file.directory:
    - name: /data/tomcat/work
    - user: tomcat
    - group: tomcat
    - dir_mode: 750
    - file_mode: 640

tomcat_config_temp_dir:
  file.directory:
    - name: /data/tomcat/temp
    - user: tomcat
    - group: tomcat
    - dir_mode: 750
    - file_mode: 640

{% if allow_ssh_from_jenkins == True %}
tomcat_jenkins_ssh_tomcat:
  ssh_auth.present:
    - user: {{ user }}
    - source: salt://_a_binaries/certs/jenkins/ssh_id_rsa.pub

{% else %}
tomcat_jenkins_ssh_tomcat_remove:
  ssh_auth.absent:
    - user: {{ user }}
{% endif %}

tomcat_log4j_xml:
  file.absent:
    - name: /data/tomcat/config/log4j.xml

tomcat_log4j2_xml:
  file.managed:
    - name: /data/tomcat/config/log4j2.xml
    - source: salt://tomcat/files/log4j2.xml
    - user: {{ user }}
    - group: {{ group }}
    - mode: 644
    - defaults:
        log_level: {{ log_level }}

tomcat_config_logging_properties:
  file.managed:
    - name: /data/tomcat/config/logging.properties
    - source: salt://tomcat/files/logging.properties
    - user: {{ user }}
    - group: {{ group }}
    - mode: 644

tomcat_config_logrotate_config:
  file.managed:
    - name: /etc/logrotate.d/tomcat
    - source: salt://tomcat/files/logrotate_tomcat.jinja
    - template: jinja
    - defaults:
        tomcat_log_dir: {{ tomcat_log_dir }}

tomcat_config_logrotate_cron:
  cron.present:
    - name: /sbin/logrotate /etc/logrotate.d/tomcat
    - user: root
    - special: '@hourly'

tomcat_clear_all_old_logs_over_7_days:
  cron.absent:
    - name: find /data/tomcat/logs -mtime +7 -delete
    - user: root
    - special: '@daily'


{% for hazelcast_xml_file in hazelcast_xml_files %}
tomcat_config_{{ hazelcast_xml_file }}:
  file.managed:
    - name: /data/tomcat/config/{{ hazelcast_xml_file }}
    - source: salt://hazelcast/files/{{ hazelcast_xml_file }}
    - template: jinja
    - user: {{ user }}
    - group: {{ group }}
    - mode: 640
    - defaults:
        hazelcasts: {{ hazelcasts|json_encode_list }}
        hazelcast_license_key: {{ hazelcast_license_key }}
{% endfor %}

tomcat_config_hazelcast-datastructures-xml-absent:
  file.absent:
    - name: /data/tomcat/config/hazelcast-datastructures.xml


{% set catalina_base = tomcat_install_dir %}
{% set data_base = app_install_dir %}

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
        memory_opts: {{ memory_opts }}
        max_threads: {{ max_threads }}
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
        installed_sbe_version: "{{ installed_sbe_version }}"
        omitstacktrace: {{ omitstacktrace }}
        persistence_provider: {{ persistence_provider }}

tomcat_app_service_config:
  file.managed:
    - name: {{ app_install_dir }}/config/ServiceConfigurationClient.properties
    - source: salt://tomcat/files/ServiceConfigurationClient.jinja
    - template: jinja
    - user: {{ user }}
    - group: {{ group }}
    - mode: 640
    - defaults:
        zk_quorum: {{ zk_quorum }}

tomcat_app_catalina_properties_config:
  file.managed:
    - name: {{ app_install_dir }}/config/catalina.properties
    - source: salt://tomcat/files/catalina.properties
    - user: {{ user }}
    - group: {{ group }}
    - mode: 640
    - replace : True

tomcat_app_kafka_client:
  file.managed:
    - name: {{ app_install_dir }}/config/client.security.properties
    - source: salt://tomcat/files/client_sec_props.jinja
    - template: jinja
    - user: {{ user }}
    - group: {{ group }}
    - mode: 640
    - defaults:
        truststore: {{ tomcat_truststore }}
        truststore_pw: {{ truststore_pw }}
        keystore: {{ blank_keystore }}
        keystore_pw: {{ blank_keystore_pw }}

tomcat_app_context:
  file.managed:
    - name: {{ app_install_dir }}/config/context.xml
    - source: salt://tomcat/files/context.jinja
    - user: {{ user }}
    - group: {{ group }}
    - mode: 640
    - replace : True

tomcat_rewrite:
  file.managed:
    - name: {{ app_install_dir }}/config/Catalina/{{ hostname }}.symphony.com/rewrite.config
    - source: salt://tomcat/files/rewrite.config
    - user: {{ user }}
    - group: {{ group }}
    - mode: 640
    - replace : True
    - makedirs: True

{% if customer_api_domain_cert == True %} #{
tomcat_api_keystore:
  file.managed:
    - name: {{ app_install_dir }}/certs/api.keystore
    - source: salt://_a_binaries/certs/{{ api_client_keystore_dir }}/{{ pod_name }}/{{ api_keystore }}
    - user: {{ user }}
    - group: {{ group }}
    - mode: 640
    - replace : True
    - makedirs: False
{% endif %} #}

tomcat_app_frontend_docbase:
  file.managed:
    - name: {{ app_install_dir }}/config/server.xml
    - source: salt://tomcat/files/server_single.jinja
    - user: {{ user }}
    - group: {{ group }}
    - template: jinja
    - mode: 640
    - defaults:
        hz_server: {{ hz_server }}
        customer_api_domain_cert: {{ customer_api_domain_cert }}
        pod_name: {{pod_name}}
        keystore_pw: {{ keystore_pw }}
        prod_wildcard_cert_pw: {{ prod_wildcard_cert_pw }}
        pod_domain_specific_keystore_password: {{ pod_domain_specific_keystore_password }}
        api_keystore: {{api_keystore}}
        api_key_alias: {{api_key_alias}}
        api_keystore_password: {{api_keystore_password}}

tomcat_verify_certs_deployment:
  certs_deployment.verify:
    - name: {{ app_install_dir }}/config/server.xml

{% endif %} #} stype check

# Google credentials file for access to BigTable (only for AWS)
{% if cloud_provider == 'aws' and persistence_provider == 'gcp.bigtable' %}

{% set gcp_bigtable_project =  salt['pillar.get'](pod_defaults + ':bigtable:project', 'localdev') %}
{% set gcp_bigtable_project =  salt['pillar.get'](pod_config + ':bigtable:project', gcp_bigtable_project) %}

{% set gcp_audience_pool =  salt['pillar.get'](pod_defaults + ':gcp_audience_pool', 'test_pool') %}
{% set gcp_audience_pool =  salt['pillar.get'](pod_config + ':gcp_audience_pool', gcp_audience_pool) %}

tomcat_google_application_credentials:
  file.managed:
    - name: {{ app_install_dir }}/config/symphony-google-access-key-file.json
    - source: salt://tomcat/files/symphony-google-access-key-file.jinja
    - user: {{ user }}
    - group: {{ group }}
    - template: jinja
    - mode: 640
    - defaults:
        gcp_audience_pool: {{ gcp_audience_pool }}
        gcp_bigtable_project: {{ gcp_bigtable_project }}
        vanity_name: {{ vanity_name }}

{% endif %}
