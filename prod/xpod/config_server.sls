{% from 'common/env_vars.sls' import env,stype,pod_defaults,pod_config,hostname,domain,
                              zk_quorum,cloud_provider,hazelcast_cloud_provider %}
{% from 'common/jolokia.sls'            import jolokia_jar, xpod_server_jolokia -%}
{% from 'tomcat/inc.sls'                import rpm_webapp_prefix %}
{% from 'symphony/repos.sls'            import webapps_repo %}
{% from 'symphony/vers.sls'             import sbe_vers,sbe_install_latest %}
{% from 'hazelcast/inc.sls'             import hazelcasts,hazelcast_xml_files,hazelcast_license_key %}
{% from 'infra/security/assets/inc.sls' import security_apps_dir %}
{% from 'infra/security/assets/services/tomcat/inc.sls' import truststore_pw, keystore_pw %}

{% set xpod_dir              = '/data/xpod' %}
{% set tomcat_dir            = '/data/tomcat' %}
{% set tomcat_keystore       = tomcat_dir + '/certs/tomcat.keystore' %}
{% set tomcat_truststore     = tomcat_dir + '/certs/tomcat.keystore' %}

{% set tomcat_truststore_pw  = truststore_pw %}
{% set tomcat_keystore_pw    = keystore_pw %}

{% set service_kafka_vers = salt['pillar.get'](pod_defaults + ':service_kafka_vers') %}
{% set service_kafka_vers = salt['pillar.get'](pod_config + ':service_kafka_vers',service_kafka_vers) %}

{% set kafka_truststore   = xpod_dir + '/config/tomcat.truststore' %}
{% set kafka_keystore     = kafka_truststore %}

{% if service_kafka_vers.startswith('1:0.8') %}
    {% set kafka_keystore      = xpod_dir + '/config/client.keystore' %}
{% endif %}

{% set kafka_keystore_pw   = keystore_pw %}
{% set kafka_truststore_pw = truststore_pw %}

{% set xpod_server = salt['grains.get']('xpod_server', False) %}

{% set xpod_jmx_port = salt['pillar.get'](pod_config + ':xpod_jmx_port', '10484') %}

{% set xpod_server_opts = salt['pillar.get'](pod_config + ':xpod_server_opts') %}
{% if xpod_server_opts is not defined or xpod_server_opts == '' %}
    {% set xpod_server_opts = salt['pillar.get'](pod_defaults + ':xpod_server_opts', '') %}
{% endif %}

{% set xpod_server_max_direct_mem = salt['pillar.get'](pod_config + ':xpod_server_max_direct_mem') %}
{% if xpod_server_max_direct_mem is not defined or xpod_server_max_direct_mem == '' %}
    {% set xpod_server_max_direct_mem = salt['pillar.get'](pod_defaults + ':xpod_server_max_direct_mem', '') %}
{% endif %}

{% set xpod_server_profile = salt['pillar.get'](pod_config + ':xpod_server_profile') %}
{% if xpod_server_profile is not defined or xpod_server_profile == '' %}
    {% set xpod_server_profile = salt['pillar.get'](pod_defaults + ':xpod_server_profile', '') %}
{% endif %}

{% set xpod_server_perm_gen = salt['pillar.get'](pod_config + ':xpod_server_perm_gen') %}
{% if xpod_server_perm_gen is not defined or xpod_server_perm_gen == '' %}
{% set xpod_server_perm_gen = salt['pillar.get'](pod_defaults + ':xpod_server_perm_gen', '') %}
{% endif %}

{% set user = 'xpod' %}
{% set group = 'xpod' %}

#add jolokia
{% set xpod_server_opts = "-javaagent:%s=port=%s,host=*,agentContext=/%s %s" % ( jolokia_jar, xpod_server_jolokia.port, xpod_server_jolokia.context, xpod_server_opts ) -%}

{# ------------------------------------------------------------------------------ #}
{# This is needed for S38 & S39 where Salt is managing the HZ configuration files #}
{# In S40 the configuration files are managed by the BE. #}
{# In S40 we only need to provide "-Dcom.symphony.cloud.provider.hazelcast" #}
{# ------------------------------------------------------------------------------ #}
{% if cloud_provider == 'gce' %}
  {% set hazelcast_config_file = 'hazelcast-tcp-client.xml' %}
{% else %}
  {% set hazelcast_config_file = 'hazelcast-aws-client.xml' %}
{% endif %}

{% set xpod_msgbus_provider = salt['pillar.get'](pod_defaults + ':xpod:msgbus_provider', 'snssqs') %}
{% if xpod_msgbus_provider == 'pubsub' %}
  {% set xpod_msgbus_config_file = 'xpod_msgbus_pubsub_config.jinja' %}
{% else %}
  {% set xpod_msgbus_config_file = 'xpod_msgbus_snssqs_config.jinja' %}
{% endif %}

{% if stype == 'xpod' or 'xpod' in stype %} #{

{% if xpod_server == True %}

symphony_xpod_server_service:
  file.managed:
    - name: /etc/systemd/system/xpod-server.service
    - source: salt://xpod/files/new_xpod_server_service.jinja
    - template: jinja
    - defaults:
        xpod_dir: {{ xpod_dir }}
        zk_quorum: {{ zk_quorum }}
        keystore: {{ kafka_keystore }}
        truststore: {{ kafka_truststore }}
        keystore_pw: {{ kafka_keystore_pw }}
        truststore_pw: {{ kafka_truststore_pw }}
        jmx_port: {{ xpod_jmx_port }}
        fqdn: {{ hostname }}.{{ domain }}
        xpod_server_opts: {{ xpod_server_opts }}
        xpod_server_max_direct_mem: {{ xpod_server_max_direct_mem }}
        xpod_server_perm_gen: {{ xpod_server_perm_gen }}
        xpod_server_profile: {{ xpod_server_profile }}

symphony_xpod_server_copy_xpod_config_file:
  file.managed:
    - name: /data/xpod/config/xpod_config.properties
    - source: salt://xpod/files/xpod_config.properties

symphony_xpod_server_copy_msgbus_config_files:
  file.managed:
    - name: /data/xpod/config/xpod_msgbus_config.json
    - source: salt://xpod/files/{{ xpod_msgbus_config_file }}
    - template: jinja

symphony_xpod_server_reload:
  cmd.run:
    - name: systemctl daemon-reload

symphony_xpod_server:
  service.running:
    - name: xpod-server
    - enable: True

{% endif %}

{% endif %} #}

