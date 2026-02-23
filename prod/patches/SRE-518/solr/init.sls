{% from 'common/env_vars.sls'                           import default_user,default_group,stype,pod_config,pod_defaults %}
{% from 'infra/security/assets/inc.sls' import security_apps_dir %}
{% from 'infra/security/assets/services/tomcat/inc.sls' import truststore_pw, keystore_pw %}

{% if stype == 'solr' or 'solr' in stype %}
{% set solr_vers = salt['pillar.get'](pod_defaults + ':solr_vers', '4.10.2-2') -%}
{% set solr_raw_available_version = salt['pkg.version']('solr') -%}
{% if solr_raw_available_version|length -%}
    # Above is giving some thing like 1:4.10.2-2 or 6.6.4-2
    {% set versionlist = solr_raw_available_version.split(':') -%}
    {% if versionlist|length > 1 %}
        {% set solr_vers = versionlist[1] -%}
    {% else -%}
        {% set solr_vers = solr_raw_available_version -%}
    {% endif -%}
{% endif -%}
{% set solr_vers = salt['pillar.get'](pod_config + ':solr_vers', solr_vers) -%}

{% set truststore_file = '/data/solr/certs/symphony_truststore' %}
# ==========================================================
# Certs & Keystores
# ==========================================================
include:
  - infra.security.assets.inc

{% set user = pillar['solr']['user'] %}
{% set group = pillar['solr']['group'] %}

## ==========================================================
## Certs
## ==========================================================
solr_install_tomcat_keystore:
  file.managed:
    - name: /data/solr/certs/keystore
    - source: salt://_a_binaries/certs/{{ security_apps_dir }}/tomcat/symphony_self_signed_wildcard.jks
    - user: {{ user }}
    - group: {{ group }}
    - mode: 644
#    - listen_in:
#      - service: solr

solr_install_tomcat_truststore:
  file.managed:
    - name: /data/solr/certs/symphony_truststore
    - source: salt://_a_binaries/certs/{{ security_apps_dir }}/tomcat/tomcat.truststore
    - user: {{ user }}
    - group: {{ group }}
    - mode: 644

{% if solr_vers == "6.6.4-2" %}
solr_change_keystore_pw:
  file.replace:
    - name: /etc/default/solr.in.sh
    - pattern: '^SOLR_SSL_KEY_STORE_PASSWORD=.*$'
    - repl: 'SOLR_SSL_KEY_STORE_PASSWORD={{ keystore_pw }}'

# ==================================================================================
# Looks like the solr6 setup is using same for keystore and truststore.
#  https://github.com/SymphonyOSF/DevOps-Salt/blob/master/salt/prod/solr/files/solr.in.sh.jinja#L117
#===================================================================================

solr_change_truststore_path:
  file.replace:
    - name: /etc/default/solr.in.sh
    - pattern: '^SOLR_SSL_TRUST_STORE=.*$'
    - repl: 'SOLR_SSL_TRUST_STORE={{ truststore_file }}'


solr_change_truststore_pw:
  file.replace:
    - name: /etc/default/solr.in.sh
    - pattern: '^SOLR_SSL_TRUST_STORE_PASSWORD=.*$'
    - repl: 'SOLR_SSL_TRUST_STORE_PASSWORD={{ truststore_pw }}'
{% endif %}

{% if solr_vers == "4.10.2-2" %}
solr_change_keystore_pw:
  file.replace:
    - name: /data/solr/etc/jetty.xml
    - pattern: '<SystemProperty name="javax\.net\.ssl\.keyStorePassword" default="[a-zA-Z0-9_-]+"/>'
    - repl: '<SystemProperty name="javax.net.ssl.keyStorePassword" default="{{ keystore_pw }}"/>'

solr_change_truststore_pw:
  file.replace:
    - name: /etc/systemd/system/solr.service
    - pattern: '-Djavax\.net\.ssl\.trustStorePassword=\w+\s+\\'
    - repl: '-Djavax.net.ssl.trustStorePassword={{truststore_pw}} \\'
{% endif %}

{% endif %}
