{% from 'infra/security/assets/inc.sls' import security_assets_source_dir, security_assets_target_dir %}

## ================================================================================================================================
## See infra/security/assets/README.txt for details
## ================================================================================================================================
# Install all symphony wildcard related artifacts
#
# Prerequisites:
# source dir: security_assets_source_dir : assets/sym/godaddy/wildcard/chat/symphony.com2_20170911_v3
# target dir: security_assets_target_dir : symphony.com3
#
# Install the following files from the source directory to the target directory
#
# symphony-private.pem            -> private key
# symphony-chain.pem              -> 1st intermediate cert
# symphony-public.pem             -> public cert
# symphony-public-private-key.pem -> public cert + private key
# symphony-full-chain.pem         -> full chain minus the public cert
# symphony-public-chain.pem       -> public + full chain
# tomcat.keystore                 -> master tomcat keystore
## ================================================================================================================================

{% set user  = 'centos' %}
{% set group = 'devops' %}

# ==========================================================
# create the sercurity apps directory
# ==========================================================
security_assets_wildcard_install_make_security_apps_dir:
  file.directory:
    - name: /data/salt/_a_binaries/certs/{{ security_assets_target_dir }}
    - user: {{ user }}
    - group: {{ group }}
    - dir_mode: 770
    - file_mode: 660
    - recurse:
        - user
        - group
        - mode

# ==========================================================
# install private key
# ==========================================================
security_assets_wildcard_install_private_key:
  file.managed:
    - name: /data/salt/_a_binaries/certs/{{ security_assets_target_dir }}/symphony-private.pem
    - source: salt://_a_binaries/certs/{{ security_assets_source_dir }}/symphony-private.pem
    - user: {{ user }}
    - group: {{ group }}
    - mode: 660

# ==========================================================
# install intermediate cert
# ==========================================================
security_assets_wildcard_install_intermediate:
  file.managed:
    - name: /data/salt/_a_binaries/certs/{{ security_assets_target_dir }}/symphony-chain.pem
    - source: salt://_a_binaries/certs/{{ security_assets_source_dir }}/symphony-chain.pem
    - user: {{ user }}
    - group: {{ group }}
    - mode: 660

# ==========================================================
# install full chain cert
# ==========================================================
security_assets_wildcard_install_full_chain:
  file.managed:
    - name: /data/salt/_a_binaries/certs/{{ security_assets_target_dir }}/symphony-full-chain.pem
    - source: salt://_a_binaries/certs/{{ security_assets_source_dir }}/symphony-full-chain.pem
    - user: {{ user }}
    - group: {{ group }}
    - mode: 660

# ==========================================================
# install full chain cert + public
# ==========================================================
security_assets_wildcard_install_public_chain:
  file.managed:
    - name: /data/salt/_a_binaries/certs/{{ security_assets_target_dir }}/symphony-public-chain.pem
    - source: salt://_a_binaries/certs/{{ security_assets_source_dir }}/symphony-public-chain.pem
    - user: {{ user }}
    - group: {{ group }}
    - mode: 660

# ==========================================================
# install public cert
# ==========================================================
security_assets_wildcard_install_public:
  file.managed:
    - name: /data/salt/_a_binaries/certs/{{ security_assets_target_dir }}/symphony-public.pem
    - source: salt://_a_binaries/certs/{{ security_assets_source_dir }}/symphony-public.pem
    - user: {{ user }}
    - group: {{ group }}
    - mode: 660

# ==========================================================
# install public cert + private key
# ==========================================================
security_assets_wildcard_install_public_private:
  file.managed:
    - name: /data/salt/_a_binaries/certs/{{ security_assets_target_dir }}/symphony-public-private-key.pem
    - source: salt://_a_binaries/certs/{{ security_assets_source_dir }}/symphony-public-private-key.pem
    - user: {{ user }}
    - group: {{ group }}
    - mode: 660
