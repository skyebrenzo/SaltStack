{% from 'common/env_vars.sls' import env,hostname,domain,client_short,pod_defaults,pod_config,zk_quorum,stype,
                                     cloud_provider,storage_cloud_provider,email_cloud_provider,
                                     hazelcast_cloud_provider %}
{% from 'tomcat/inc.sls' import webapps_list,webclients_list,
                                rpm_install_webapps,rpm_install_webclients,
                                rpm_webapp_prefix,rpm_webclient_prefix %}
{% from 'common/provider_vmargs.sls' import provider_vmargs %}
{% from 'hazelcast/inc.sls' import hazelcasts,hazelcast_xml_files,hazelcast_license_key %}

{% set user = 'tomcat' %}
{% set group = 'tomcat' %}

{% set create_tomcat_instance = '/opt/tomcat/bin/create-tomcat.sh' %}
{% set tomcat_install_dir = '/opt/tomcat' %}
{% set app_install_dir = '/data/tomcat' %}

{% set truststore_pw = salt['pillar.get'](pod_defaults + ':truststore_pw:tomcat') %}
{% set keystore_pw = salt['pillar.get'](pod_defaults + ':keystore_pw:tomcat') %}

{% set kafka_truststore = '/data/tomcat/certs/client.keystore' %}
{% set kafka_truststore_pw = 'test1234' %}
{% set kafka_keystore = '/data/tomcat/certs/client.keystore' %}
{% set kafka_keystore_pw = 'test1234' %}

{% set memory_opts = '-Xms5048m -Xmx5048m -XX:MaxPermSize=256m' %}

{% if env == 'deathstar' or env == 'hyperdrive' %}
{% set memory_opts = '-Xss256k -Xms512m -Xmx1024m -XX:MaxPermSize=256m' %}
{% endif %}

{% set max_threads = '3000' %}

{% set remote_debug = salt['grains.get']('remote_debug', False) %}
{% set vanity_name = salt['pillar.get'](pod_config + ':vanity_name') %}

{% set enable_allowed_domains = salt['pillar.get'](pod_config + ':enable_allowed_domains', True) %}
{% set allowed_domains_list = salt['pillar.get'](pod_config + ':allowed_domains') %}
{% if allowed_domains_list is not defined or allowed_domains_list == '' %}
{% set allowed_domains_list = salt['pillar.get'](pod_defaults + ':allowed_domains') %}
{% endif %}

{% if allowed_domains_list is not defined or allowed_domains_list == '' %}
{% set allowed_domains = 'symphony.com' %}
{% else %}
{% set allowed_domains = allowed_domains_list|join(',') %}
{% endif %}

{% set disable_ib = salt['pillar.get'](pod_config + ':disable_ib', False) %}

{% if env == 'prod' or env == 'uat' %}
{% set log_level = salt['pillar.get'](pod_config + ':sbe_log_level', 'INFO') %}
{% else %}
{% set log_level = salt['pillar.get'](pod_config + ':sbe_log_level', 'DEBUG') %}
{% endif %}

{% set hz_client_only = salt['pillar.get'](pod_config + ':hz_client_only') %}
{% if hz_client_only is not defined or hz_client_only == '' %}
{% set hz_client_only = salt['grains.get']('hz_client_only', False) %}
{% endif %}

{% set hz_server = salt['pillar.get'](pod_config + ':hz_server') %}
{% if hz_server is not defined or hz_server == '' %}
{% set hz_server = salt['grains.get']('hz_server', False) %}
{% endif %}

{% if hz_server == True %}
{% set memory_opts = '-Xms10240m -Xmx10240m -XX:MaxPermSize=256m' %}
{% endif %}

{% if hz_client_only == True %}
{% set memory_opts = '-Xms10240m -Xmx10240m -XX:MaxPermSize=256m' %}
{% endif %}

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

{% set keymanager_max_connections = salt['pillar.get'](pod_config + ':keymanager_max_connections') %}

tomcat_config_systemd_service:
  file.managed:
    - name: /etc/systemd/system/tomcat.service
    - source: salt://tomcat/files/tomcat_service.jinja
    - user: {{ user }}
    - group: {{ group }}
    - mode: 644

tomcat_config_certs:
  file.recurse:
    - name: /data/tomcat/certs
    - source: salt://_a_binaries/certs/tomcat
    - include_empty: True
    - user: {{ user }}
    - group: {{ group }}
    - dir_mode: 750
    - file_mode: 640

tomcat_config_kafka_cert:
  file.managed:
    - name: /data/tomcat/certs/client.keystore
    - source: salt://_a_binaries/certs/kafka/client.keystore
    - user: {{ user }}
    - group: {{ group }}
    - mode: 640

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

{# NOTE: tomcat logs dir/files need to be readable by the logstash user -#}
{# TODO: later, tomcat service will be "locked down" and logstash user added to the tomcat group -#}
{#       at that point, we can change tomcat dir/files to remove world read perms -#}
tomcat_config_logs_dir:
  file.directory:
    - name: /data/tomcat/logs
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

tomcat_log4j2_xml:
  file.managed:
    - name: /data/tomcat/config/log4j2.xml
    - source: salt://tomcat/files/log4j2.xml
    - user: {{ user }}
    - group: {{ group }}
    - mode: 644
    - defaults:
        log_level: {{ log_level }}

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
        keystore_pw: {{ keystore_pw }}
        memory_opts: {{ memory_opts }}
        max_threads: {{ max_threads }}
        http_port: 8080
        https_port: 8443
        ajp_port: 8009
        command_port: 8005
        log4j2_conf: 'file:/data/tomcat/config/log4j2.xml'
        remote_debug: {{ remote_debug }}
        client_short: {{ client_short }}
        disable_ib: {{ disable_ib }}
        hz_client_only: {{ hz_client_only }}
        hz_server: {{ hz_server }}
        mock_directory: {{ mock_directory }}
        provider_vmargs: {{ provider_vmargs }}
        vanity_name: {{vanity_name}}
        env: {{ env }}
        cloud_provider: {{ cloud_provider }}
        enable_xpod_healthcheck: {{ enable_xpod_healthcheck }}
        storage_cloud_provider: {{ storage_cloud_provider }}
        email_cloud_provider: {{ email_cloud_provider }}
        hazelcast_cloud_provider: {{ hazelcast_cloud_provider }}
        keymanager_max_connections: {{ keymanager_max_connections }}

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
        truststore: {{ kafka_truststore }}
        truststore_pw: {{ kafka_truststore_pw }}
        keystore: {{ kafka_keystore }}
        keystore_pw: {{ kafka_keystore_pw }}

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
    - name: {{ app_install_dir }}/config/Catalina/{{hostname}}.symphony.com/rewrite.config
    - source: salt://tomcat/files/rewrite.config
    - user: {{ user }}
    - group: {{ group }}
    - mode: 640
    - replace : True

tomcat_app_frontend_docbase:
  file.managed:
    - name: {{ app_install_dir }}/config/server.xml
    - source: salt://tomcat/files/server_single.jinja
    - user: {{ user }}
    - group: {{ group }}
    - mode: 640
