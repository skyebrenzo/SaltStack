{% from 'common/env_vars.sls' import env,hostname,domain,client_short,pod_defaults,pod_config,zk_quorum,stype,
                                     pod_name, cloud_provider,storage_cloud_provider,email_cloud_provider,
                                     hazelcast_cloud_provider,dao_storage,allinone_ha,hostname_prefix,pod_name %}
{% from 'infra/security/assets/inc.sls'                 import security_apps_dir %}
{% from 'infra/security/assets/services/tomcat/inc.sls' import truststore_pw, keystore_pw %}

{% set app_install_dir = '/data/tomcat' %}

{% if ( stype == 'tomcat' or 'tomcat' in stype ) or ( stype == 'mt-hazelcast' or 'mt-hazelcast' in stype ) %}

{% set user = 'tomcat' %}
{% set group = 'tomcat' %}
# ==========================================================
# Certs & Keystores
# ==========================================================
include:
  - infra.security.assets.inc

tomcat_config_tomcat_symphony_self_signed_wildcard_keystore:
  file.managed:
    - name: /data/tomcat/certs/symphony_self_signed_wildcard.jks
    - source: salt://_a_binaries/certs/{{ security_apps_dir }}/tomcat/symphony_self_signed_wildcard.jks
    - user: {{ user }}
    - group: {{ group }}
    - mode: 640

tomcat_config_tomcat_truststore:
  file.managed:
    - name: /data/tomcat/certs/tomcat.truststore
    - source: salt://_a_binaries/certs/{{ security_apps_dir }}/tomcat/tomcat.truststore
    - user: {{ user }}
    - group: {{ group }}
    - mode: 640

 #================================================
 #
 # Change the password in the environment.sh
 #
 #================================================

tomcat_change_trustore_pw_in_env_sh:
  file.replace:
    - name: {{ app_install_dir }}/config/environment.sh
    - pattern: '-Djavax.net.ssl.trustStorePassword=\w+\s+\\$'
    - repl: '-Djavax.net.ssl.trustStorePassword={{ truststore_pw }} \\'

tomcat_change_keystore_pw_in_server_xml:
  file.replace:
    - name: {{ app_install_dir }}/config/server.xml
    - pattern: 'keystorePass=\"j\w*-\w*"'
    - repl: 'keystorePass="{{ keystore_pw }}"'
 {% endif %} #}