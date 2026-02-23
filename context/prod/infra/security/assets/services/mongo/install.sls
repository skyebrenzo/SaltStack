{% from 'infra/security/assets/inc.sls' import security_assets_source_dir, security_assets_target_dir %}

## ================================================================================================================================
## See infra/security/assets/README.txt for details
## ================================================================================================================================
# Install security artifacts required for mongo
#
# Prerequisites:
# source dir: security_assets_source_dir : assets/sym/godaddy/wildcard/chat/symphony.com2_20170911_v3
# target dir: security_assets_target_dir : symphony.com3/mongo
#
# Install the following artifacts from the source directory to the target directory
#
# symphony-public-private-key.pem  -> symphony.com3/mongo/mongodb.pem
# symphony-full-chain.pem          -> symphony.com3/mongo/mongoCA.pem
# ==========================================================

{% set user  = 'centos' %}
{% set group = 'devops' %}

{% set security_apps_mongo_dir  = security_assets_target_dir + '/mongo' %}

# ==========================================================
# create the $security_apps_dir/mongo sub-directory
# ==========================================================
security_assets_services_install_make_dir_mongo2:
  file.directory:
    - name: /data/salt/_a_binaries/certs/{{ security_apps_mongo_dir }}
    - user: {{ user }}
    - group: {{ group }}
    - dir_mode: 770
    - file_mode: 660
    - recurse:
        - user
        - group
        - mode

# ==========================================================
# mongo - install public cert + private key
# ==========================================================
security_assets_services_install_mongo_wildcard_public:
  file.managed:
    - name: /data/salt/_a_binaries/certs/{{ security_apps_mongo_dir }}/mongodb.pem
    - source: salt://_a_binaries/certs/{{ security_assets_source_dir }}/symphony-public-private-key.pem
    - user: {{ user }}
    - group: {{ group }}
    - mode: 660

# ==========================================================
# mongo - install full chain cert
# ==========================================================
security_assets_services_install_mongo_wildcard_intermediate:
  file.managed:
    - name: /data/salt/_a_binaries/certs/{{ security_apps_mongo_dir }}/mongoCA.pem
    - source: salt://_a_binaries/certs/{{ security_assets_source_dir }}/symphony-full-chain.pem
    - user: {{ user }}
    - group: {{ group }}
    - mode: 660


