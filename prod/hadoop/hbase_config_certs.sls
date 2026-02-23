{% from 'infra/security/assets/inc.sls' import security_apps_dir %}

{% set hbase_user = 'hbase' %}
{% set hbase_group = 'hbase' %}

hbase_install_certs:
  file.managed:
    - name: /data/hbase/certs/keystore
    - source: salt://_a_binaries/certs/{{ security_apps_dir }}/tomcat/symphony_self_signed_wildcard.jks
    - user: {{ hbase_user }}
    - group: {{ hbase_group }}
    - dir_mode: 750
    - mode: 640

hbase_install_truststore:
  file.managed:
    - name: /data/hbase/certs/symphony_truststore
    - source: salt://_a_binaries/certs/{{ security_apps_dir }}/tomcat/tomcat.truststore
    - user: {{ hbase_user }}
    - group: {{ hbase_group }}
    - dir_mode: 750
    - mode: 640
