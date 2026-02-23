{% from 'infra/security/assets/inc.sls' import security_assets_source_dir, security_assets_target_dir %}

## ================================================================================================================================
## See infra/security/assets/README.txt for details
## ================================================================================================================================
# Install security artifacts required for tomcat, excluding client specific ones
#
# Prerequisites:
# source dir: security_assets_source_dir : assets/sym/godaddy/wildcard/chat/symphony.com2_20170911_v3
# target dir: security_assets_target_dir : symphony.com3/tomcat
#
# Install the following artifacts from the source directory to the target directory
#
# tomcat.keystore                 -> symphony.com3/tomcat/tomcat keystore
# tomcat.keystore                 -> symphony.com3/tomcat/apibridge/truststore
# support-portal.cert             -> symphony.com3/tomcat/support-portal.cert
# ==========================================================

{% set user  = 'centos' %}
{% set group = 'devops' %}

{% set security_apps_tomcat_dir = security_assets_target_dir + '/tomcat' %}

# ==========================================================
# create the security_apps_dir + '/tomcat' directory
# ==========================================================
security_assets_services_install_make_dir_tomcat:
  file.directory:
    - name: /data/salt/_a_binaries/certs/{{ security_apps_tomcat_dir }}
    - user: {{ user }}
    - group: {{ group }}
    - dir_mode: 770
    - file_mode: 660
    - recurse:
        - user
        - group
        - mode

# ==========================================================
# tomcat - install tomcat.keystore
# ==========================================================
security_assets_services_install_tomcat_keystore:
  file.managed:
    - name: /data/salt/_a_binaries/certs/{{ security_apps_tomcat_dir }}/tomcat.keystore
    - source: salt://_a_binaries/certs/{{ security_assets_source_dir }}/tomcat.keystore
    - user: {{ user }}
    - group: {{ group }}
    - mode: 660

# ==========================================================
# tomcat - install apibridge/truststore
# ==========================================================
security_assets_services_install_tomcat_apibridge:
  file.managed:
    - name: /data/salt/_a_binaries/certs/{{ security_apps_tomcat_dir }}/apibridge/truststore
    - source: salt://_a_binaries/certs/{{ security_assets_source_dir }}/tomcat.keystore
    - user: {{ user }}
    - group: {{ group }}
    - mode: 660
    - dir_mode: 770
    - makedirs: True

# ==========================================================
# tomcat - install support portal cert
# ==========================================================
security_assets_services_install_tomcat_support_portal:
  file.managed:
    - name: /data/salt/_a_binaries/certs/{{ security_apps_tomcat_dir }}/support-portal.cert
    - source: salt://_a_binaries/certs/{{ security_assets_source_dir }}/support-portal.cert
    - user: {{ user }}
    - group: {{ group }}
    - mode: 660
