{#
 # Description:
 #   - this state generates the non-sensitive, pod-specific, tomcat-related config values
 #   - this state then loads these generated values into consul under the "/gen" path
-#}

{% from 'common/env_vars.sls' import env,hostname,domain,user,group,pod_name,
                                     client_short,pod_defaults,pod_config,zk_quorum,stype,
                                     cloud_provider,storage_cloud_provider,email_cloud_provider,
                                     hazelcast_cloud_provider %}
{% from 'common/provider_vmargs.sls' import provider_vmargs %}
{% from 'hazelcast/inc.sls' import hazelcasts,hazelcast_xml_files,hazelcast_license_key %}

{# -#}
{# Consul Settings -#}
{# -#}
{% set consul_load_dir = '/data/consul/load/tomcat' %}
{% set consul_rest_uri = 'http://consul-' + env + '.symphony.com:8500/v1/kv' %}
{% set consul_gen_tomcat_uri = consul_rest_uri + '/gen/' + env + '/pods/' + pod_name + '/tomcat' %}

{# -#}
{# Tomcat Settings -#}
{# -#}
{% set create_tomcat_instance = '/opt/tomcat/bin/create-tomcat.sh' %}
{% set tomcat_install_dir = '/opt/tomcat' %}
{% set app_install_dir = '/data/tomcat' %}
{% set catalina_base = tomcat_install_dir %}
{% set data_base = app_install_dir %}

{% set truststore_pw = salt['pillar.get'](pod_defaults + ':truststore_pw:tomcat') %}
{% set keystore_pw = salt['pillar.get'](pod_defaults + ':keystore_pw:tomcat') %}

{% set kafka_truststore = '/data/tomcat/certs/client.keystore' %}
{% set kafka_truststore_pw = 'test1234' %}
{% set kafka_keystore = '/data/tomcat/certs/client.keystore' %}
{% set kafka_keystore_pw = 'test1234' %}

{% set memory_opts_multi_med = '-Xss256k -Xms512m -Xmx1024m -XX:MaxPermSize=256m' %}
{% set memory_opts_single_large = '-Xms5048m -Xmx5048m -XX:MaxPermSize=256m' %}
{% set memory_opts = memory_opts_multi_med %}

{% if env == 'deathstar' or env == 'hyperdrive' %}
{% set memory_opts_single_large = memory_opts_multi_med %}
{% endif %}

{% set max_threads_med = '1000' %}
{% set max_threads_single_large = '3000' %}
{% set max_threads = max_threads_med %}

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
{% set memory_opts_single_large = '-Xms10240m -Xmx10240m -XX:MaxPermSize=256m' %}
{% endif %}

{% if hz_client_only == True %}
{% set memory_opts_single_large = '-Xms10240m -Xmx10240m -XX:MaxPermSize=256m' %}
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
{% set kafka_ingestion_first = salt['pillar.get'](pod_config + ':kafka_ingestion_first', 'true') %}

{% set consul_boot = salt['grains.get']('consul_boot', False) %}

{% if consul_boot == True %}

tomcat_consul_start:
  cmd.run:
    - name: echo "loading tomcat configs to consul..."

tomcat_consul_dirs:
  file.directory:
    - name: {{ consul_load_dir }}
    - makedirs: True
    - user: {{ user }}
    - group: {{ group }}
    - dir_mode: 750
    - file_mode: 640
    - recurse:
      - user
      - group
      - mode

tomcat_consul_catalina_opts_top:
  file.managed:
    - name: {{ consul_load_dir }}/catalina_opts_top.txt
    - source: salt://tomcat/files/consul/catalina_opts_top.jinja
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
        env: {{ env }}
        cloud_provider: {{ cloud_provider }}
        enable_xpod_healthcheck: {{ enable_xpod_healthcheck }}
        storage_cloud_provider: {{ storage_cloud_provider }}
        email_cloud_provider: {{ email_cloud_provider }}
        hazelcast_cloud_provider: {{ hazelcast_cloud_provider }}
        keymanager_max_connections: {{ keymanager_max_connections }}
        kafka_ingestion_first: {{ kafka_ingestion_first }}

tomcat_consul_gen_catalina_opts_top:
  http.query:
    - name: {{ consul_gen_tomcat_uri }}/catalina_opts_top
    - method: 'PUT'
    - data_file: {{ consul_load_dir }}/catalina_opts_top.txt
    - status: 200

{% else %}

tomcat_consul_noop:
  cmd.run:
    - name: echo "consul_boot grain is not set:"" skipping..."

{% endif %}
