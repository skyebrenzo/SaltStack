{% from 'common/env_vars.sls' import env,stype,pod_defaults,pod_config,hostname,domain,
                              zk_quorum,cloud_provider,hazelcast_cloud_provider %}
{% from 'common/jolokia.sls'            import jolokia_jar, xpod_client_jolokia -%}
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

{% set xpod_client = salt['grains.get']('xpod_client', False) %}

{% set xpod_jmx_port = salt['pillar.get'](pod_config + ':xpod_jmx_port', '10484') %}

{% set topology = salt['pillar.get'](pod_config + ':topology') %}

{% set pod_instance_type = salt['pillar.get'](pod_config + ':pod_instance_type', 'm4.2xlarge') %}
# ==========================================================
#set GC variables for non ca_1x1 and ca_1x3 pods
{% set xpod_client_opts = salt['pillar.get'](pod_config + ':xpod_client_opts') %}
{% if xpod_client_opts is not defined or xpod_client_opts == '' %}
{% set xpod_client_opts = salt['pillar.get'](pod_defaults + ':xpod_client_opts', '') %}
{% endif %}

#set GC variables for 1m, ca1x1 and allinone pods
{% if topology in ['ca_1x1','1m','allinone'] %}
{% set xpod_client_opts = salt['pillar.get'](pod_config + ':xpod_client_opts', '-XX:+UseParallelGC -Xmx2g -Xms2g') %}
{% endif %}

#set GC variables for 3m, ca1x3
{% if topology in ['ca_1x3','3m'] %}
{% set xpod_client_opts = salt['pillar.get'](pod_config + ':xpod_client_opts', '-XX:+UseParallelGC -Xmx2g -Xms2g') %}
{% endif %}

#set GC variables r5.large, m4.xlarge instance type for ca_1x1, 1m, allinone, ca_1x3, 3m pods
{% if pod_instance_type in ['r5.large','m4.xlarge'] and topology in ['ca_1x1', '1m', 'allinone', 'ca_1x3', '3m'] %}
{% set xpod_client_opts = salt['pillar.get'](pod_config + ':xpod_client_opts', '-XX:+UseParallelGC -Xmx1g -Xms1g') %}
{% endif %}
# ==========================================================

{% set xpod_client_max_direct_mem = salt['pillar.get'](pod_config + ':xpod_client_max_direct_mem') %}
{% if xpod_client_max_direct_mem is not defined or xpod_client_max_direct_mem == '' %}
    {% set xpod_client_max_direct_mem = salt['pillar.get'](pod_defaults + ':xpod_client_max_direct_mem', '') %}
{% endif %}

{% set xpod_client_perm_gen = salt['pillar.get'](pod_config + ':xpod_client_perm_gen') %}
{% if xpod_client_perm_gen is not defined or xpod_client_perm_gen == '' %}
    {% set xpod_client_perm_gen = salt['pillar.get'](pod_defaults + ':xpod_client_perm_gen', '') %}
{% endif %}

{% set xpod_client_profiles = salt['pillar.get'](pod_config + ':xpod_client_profiles') %}
{% if xpod_client_profiles is not defined or xpod_client_profiles == '' %}
    {% set xpod_client_profiles = salt['pillar.get'](pod_defaults + ':xpod_client_profiles', 'client,netty') %}
{% endif %}

{% set user = 'xpod' %}
{% set group = 'xpod' %}

#add jolokia
{% set xpod_client_opts = "-javaagent:%s=port=%s,host=*,agentContext=/%s %s" % ( jolokia_jar, xpod_client_jolokia.port, xpod_client_jolokia.context, xpod_client_opts ) -%}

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

{% if stype == 'xpod' or 'xpod' in stype %} #{

{% if xpod_client == True %}

{% for hazelcast_xml_file in hazelcast_xml_files %}
symphony_xpod_copy_{{ hazelcast_xml_file }}:
  file.managed:
    - name: {{ xpod_dir }}/{{ hazelcast_xml_file }}
    - source: salt://hazelcast/files/{{ hazelcast_xml_file }}
    - template: jinja
    - user: {{ user }}
    - group: {{ group }}
    - mode: 640
    - defaults:
        hazelcasts: {{ hazelcasts|json_encode_list }}
        hazelcast_license_key: {{ hazelcast_license_key }}
{% endfor %}

symphony_xpod_client_service:
  file.managed:
    - name: /etc/systemd/system/xpod-client.service
    - source: salt://xpod/files/xpod_client_service.jinja
    - template: jinja
    - defaults:
        xpod_dir: {{ xpod_dir }}
        zk_quorum: {{ zk_quorum }}
        keystore: {{ kafka_keystore }}
        truststore: {{ kafka_truststore }}
        keystore_pw: {{ kafka_keystore_pw }}
        truststore_pw: {{kafka_truststore_pw}}
        jmx_port: {{ xpod_jmx_port }}
        fqdn: {{ hostname }}.{{ domain }}
        xpod_client_opts: {{ xpod_client_opts }}
        xpod_client_max_direct_mem: {{ xpod_client_max_direct_mem }}
        xpod_client_perm_gen: {{ xpod_client_perm_gen }}
        xpod_client_profiles: {{ xpod_client_profiles }}

symphony_xpod_config_replace_me_hz_client_cfg_file_remove_after_BE-398_in_prod_1:
  file.replace:
    - name: {{ xpod_dir }}/run-xpod-client.sh
    - pattern: -Dcom.symphony.hazelcast.clientConfigFileName=hazelcast-ec2-client.xml
    - repl: -Dcom.symphony.hazelcast.clientConfigFileName={{ hazelcast_config_file }}

symphony_xpod_config_replace_me_hz_client_cfg_file_remove_after_BE-398_in_prod_2:
  file.replace:
    - name: {{ xpod_dir }}/run-xpod-client.sh
    - pattern: -Dcom.symphony.hazelcast.clientConfigFileName=\$HZ_CLIENT_CFG_FILE
    - repl: -Dcom.symphony.hazelcast.clientConfigFileName={{ hazelcast_config_file }}

symphony_xpod_config_replace_me_hz_client_cfg_file:
  file.replace:
    - name: {{ xpod_dir }}/run-xpod-client.sh
    - pattern: <REPLACE_ME_HZ_CLIENT_CFG_FILE>
    - repl: {{ hazelcast_config_file }}

symphony_xpod_replace_run-xpod-client_cloud_provider_hazelcast:
  file.replace:
    - name: {{ xpod_dir }}/run-xpod-client.sh
    - pattern: -Dcom.symphony.cloud.provider.hazelcast=aws
    - repl: -Dcom.symphony.cloud.provider.hazelcast={{ hazelcast_cloud_provider }}

symphony_xpod_client_reload:
  cmd.run:
    - name: systemctl daemon-reload

symphony_xpod_client:
  service.running:
    - name: xpod-client
    - enable: False

{% endif %}

{% endif %} #}
