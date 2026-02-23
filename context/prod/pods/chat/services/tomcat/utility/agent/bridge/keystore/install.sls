{% from 'infra/security/assets/inc.sls' import security_apps_dir %}

## ==================================================================
## install the trustore/keystore associated with the api bridge
##
## this artifact is currently a copy of tomcat.keystore but can be
## replaced with a client specific keystore
## ==================================================================

{% set security_apps_tomcat_dir = security_apps_dir + '/tomcat' %}

pods_chat_services_tomcat_utility_agent_bridge_keystore_install:
  file.managed:
    - name: /data/tomcat/certs/truststore
    - source: salt://_a_binaries/certs/{{ security_apps_tomcat_dir }}/apibridge/truststore
    - user: tomcat
    - group: tomcat
    - mode: 640
    - replace: false
    
