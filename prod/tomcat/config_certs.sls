{% from 'common/env_vars.sls' import pod_name,pod_config,stype_list %}

{% from 'infra/security/assets/inc.sls' import security_apps_dir %}
{% set app_install_dir = '/data/tomcat' %}
{% set user = 'tomcat' %}
{% set group = 'tomcat' %}

{% set api_client_keystore_dir  = 'clients/tomcat/apibridge/' %}
{% set api_keystore             = salt['pillar.get'](pod_config + ':api_keystore') %}
{% set customer_api_domain_cert = salt['pillar.get'](pod_config + ':enable_customer_api_domain_cert', False) %}

{% if 'tomcat' in stype_list or 'mt-hazelcast' in stype_list %}

tomcat_certs_dir:
  file.directory:
    - name: /data/tomcat/certs/
    - user: tomcat
    - group: tomcat
    - dir_mode: 750
    - file_mode: 640

tomcat_config_tomcat_support_portal_cert:
  file.managed:
    - name: /data/tomcat/certs/support-portal.cert
    - source: salt://_a_binaries/certs/{{ security_apps_dir }}/tomcat/support-portal.cert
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

tomcat_config_tomcat_blank_keystore:
  file.managed:
    - name: /data/tomcat/certs/blank.keystore
    - source: salt://_a_binaries/certs/{{ security_apps_dir }}/tomcat/blank.keystore
    - user: {{ user }}
    - group: {{ group }}
    - mode: 640

#tomcat_config_tomcat_prod_wildcard_keystore:
#  file.managed:
#    - name: /data/tomcat/certs/symphony_prod_wildcard.jks
#    - source: salt://_a_binaries/certs/{{ security_apps_dir }}/tomcat/symphony_prod_wildcard.jks
#    - user: {{ user }}
#    - group: {{ group }}
#    - mode: 640

tomcat_config_tomcat_symphony_self_signed_wildcard_keystore:
  file.managed:
    - name: /data/tomcat/certs/symphony_self_signed_wildcard.jks
    - source: salt://_a_binaries/certs/{{ security_apps_dir }}/tomcat/symphony_self_signed_wildcard.jks
    - user: {{ user }}
    - group: {{ group }}
    - mode: 640

tomcat_config_tomcat_pod_specific_keystore:
  file.managed:
    - name: /data/tomcat/certs/{{pod_name}}.jks
    - source: salt://_a_binaries/ssl_certDB/certs_by_pod/{{pod_name}}/{{pod_name}}.jks
    - user: {{ user }}
    - group: {{ group }}
    - mode: 640

{% if customer_api_domain_cert %}
tomcat_api_keystore:
  file.managed:
    - name: {{ app_install_dir }}/certs/api.keystore
    - source: salt://_a_binaries/certs/{{ api_client_keystore_dir }}/{{ pod_name }}/{{ api_keystore }}
    - user: {{ user }}
    - group: {{ group }}
    - mode: 640
    - replace : True
    - makedirs: False
{% endif %} # customer_api_domain_cert

{% endif %} # stype_list
