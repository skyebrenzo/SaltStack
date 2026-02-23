{% from 'infra/security/assets/inc.sls' import security_apps_dir %}

## ==================================================================
## install the trustore/keystore associated with tomcat
## ==================================================================

{% set security_apps_tomcat_dir = security_apps_dir + '/tomcat' %}

pods_chat_services_tomcat_util_keystore_tomcat_keystore_install:
  file.managed:
    - name: /data/tomcat/certs/tomcat.keystore
    - source: salt://_a_binaries/certs/{{ security_apps_tomcat_dir }}/tomcat.keystore
    - user: tomcat
    - group: tomcat
    - mode: 640

pods_chat_services_tomcat_util_keystore_tomcat_keystore_install_wenger:
  file.managed:
    - name: /data/utils/certs/tomcat.keystore
    - source: salt://_a_binaries/certs/{{ security_apps_tomcat_dir }}/tomcat.keystore
    - user: root
    - group: root
    - mode: 640


