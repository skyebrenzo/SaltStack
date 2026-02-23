{% from 'infra/security/assets/inc.sls' import security_apps_dir %}

{% set user = pillar['solr']['user'] %}
{% set group = pillar['solr']['group'] %}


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
    