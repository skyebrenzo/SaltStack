{% from 'common/env_vars.sls' import env,pod_defaults,pod_config,pod_region,
                                     hostname,domain,stype,user,group,zk_quorum,repo_base_url %}
{% from 'symphony/repos.sls' import webapps_repo %}
{% from 'symphony/vers.sls' import sbe_vers,
                                   sfe_admin_vers,sfe_login_vers,sfe_client_vers,
                                   dir_schema_vers,
                                   sbe_install_latest, sfe_install_latest %}

{% from 'common/provider_vmargs.sls'                    import provider_vmargs %}
{% from 'infra/security/assets/inc.sls'                 import security_apps_dir %}
{% from 'infra/security/assets/services/tomcat/inc.sls' import truststore_pw, keystore_pw %}
{% from 'infra/security/assets/services/tomcat/inc.sls' import truststore_pw, keystore_pw, symphony_pki_wildcard %}

{% set wenger_user = 'root' %}
{% set wenger_group = 'root' %}
{% set blank_keystore    = '/data/tomcat/certs/blank.keystore' %}
{% set blank_keystore_pw = salt['pillar.get'](pod_defaults + ':blank_keystore_password') %}


{% set pod_id = salt['pillar.get'](pod_config + ':pod_id') %}

{% set wenger_dir = '/data/utils' %}

# ==========================================================
# Certs & Keystores
# ==========================================================
include:
  - infra.security.assets.inc
{% set keystore_pw = blank_keystore_pw %}
{% set keystore      = wenger_dir + '/certs/blank.keystore' %}
{% set truststore    = wenger_dir + '/certs/tomcat.truststore' %}

{% set kafka_truststore_pw = truststore_pw %}
{% set kafka_keystore_pw   = blank_keystore_pw %}

{% set use_vault = salt['pillar.get'](pod_defaults + ':vault:enable:wenger', False) %}

wenger_clean_old_dir:
  cmd.run:
    - name: rm -rf /data/wenger

wenger_make_cache:
  cmd.run:
    - name: yum makecache

wenger_test_sbe_vers:
  cmd.run:
    - name: echo "sbe_vers:"" {{ sbe_vers }}"

wenger_test_repo:
  cmd.run:
    - name: echo "repo:"" {{ webapps_repo }}"

{% if sbe_install_latest == 'True' %} #{
{### latest versions ############################################}
wenger_install_latest:
  pkg.latest:
    - fromrepo: {{ webapps_repo }}
    - pkgs:
      - symphony-wenger
{% else %}
{### fixed versions ###########################################}
wenger_install_fixed:
  pkg.installed:
    - fromrepo: {{ webapps_repo }}
    - pkgs:
      - symphony-wenger: {{ sbe_vers }}
{% endif %}

wenger_conf_dir:
  file.directory:
    - name: {{ wenger_dir }}/conf
    - user: {{ wenger_user }}
    - group: {{ wenger_user }}
    - mode: 755
    - makedirs: True

wenger_log_dir:
  file.directory:
    - name: {{ wenger_dir }}/logs
    - user: {{ wenger_user }}
    - group: {{ wenger_user }}
    - mode: 777
    - makedirs: True

wenger_symphony_log:
  file.managed:
    - name: {{ wenger_dir }}/logs/symphony.log
    - user: {{ wenger_user }}
    - group: {{ wenger_group }}
    - mode: 666
    - replace: False

wenger_certs_dir:
  file.directory:
    - name: /data/certs
    - user: {{ user }}
    - group: {{ group }}
    - mode: 755
    - makedirs: True

wenger_new_certs_dir:
  file.directory:
    - name: /data/utils/certs
    - user: {{ user }}
    - group: {{ group }}
    - mode: 755
    - makedirs: True

## ==========================================================
## Certs
## ==========================================================
#wenger_install_tomcat_keystore:
#  file.recurse:
#    - name: {{ wenger_dir }}/certs
#    - source: salt://_a_binaries/certs/{{ security_apps_dir }}/tomcat
#    - include_empty: True
#    - user: {{ wenger_user }}
#    - group: {{ wenger_group }}
#    - dir_mode: 755
#    - file_mode: 644

{% if use_vault %}

wenger_install_tomcat_keystore:
  vault_file.managed:
    - name: {{ wenger_dir }}/certs/blank.keystore
    - vault_path: {{ salt['certs_vault.get_cert_vault_path']('blank') }}
    - vault_key: jks_keystore_b64
    - encoding: base64
    - user: {{ wenger_user }}
    - group: {{ wenger_group }}
    - mode: 644

wenger_install_tomcat_truststore:
  vault_file.managed:
    - name: {{ wenger_dir }}/certs/tomcat.truststore
    - vault_path: {{ salt['certs_vault.get_cert_vault_path']('tomcat') }}
    - vault_key: jks_truststore_b64
    - encoding: base64
    - user: {{ wenger_user }}
    - group: {{ wenger_user }}
    - mode: 640
{% if symphony_pki_wildcard != "symphony_self_signed_wildcard_pem" %}
    - replace: false
{% endif %}


{% if symphony_pki_wildcard != "symphony_self_signed_wildcard_pem" %}
wenger_config_tomcat_truststore_entry_network:
  certs_jks.manage_trusted_cert_entries:
    - name: "{{ wenger_dir }}/certs/tomcat.truststore:symphony_pki_network_{{ env }}"
    - cert_name: {{ symphony_pki_wildcard }}
    - jks_path: {{ wenger_dir }}/certs/tomcat.truststore
    - jks_alias_name: symphony_pki_network_{{ env }}
    {# - pod_name:  #}
    - passphrase: {{ truststore_pw}}
    - CN: Symphony Root CA
{% endif %}

{% else %}

wenger_install_tomcat_keystore:
  file.managed:
    - name: {{ wenger_dir }}/certs/blank.keystore
    - source: salt://_a_binaries/certs/{{ security_apps_dir }}/tomcat/blank.keystore
    - user: {{ wenger_user }}
    - group: {{ wenger_group }}
    - mode: 644

wenger_install_tomcat_truststore:
  file.managed:
    - name: {{ wenger_dir }}/certs/tomcat.truststore
    - source: salt://_a_binaries/certs/{{ security_apps_dir }}/tomcat/tomcat.truststore
    - user: {{ wenger_user }}
    - group: {{ wenger_group }}
    - mode: 644

{% endif %}


#wenger_perms:
#  cmd.run:
#    - name: chown -R {{ wenger_user }}.{{ wenger_user }} {{ wenger_dir }}

wenger_test1:
  cmd.run:
    - name: echo zkaddress {{ zk_quorum }}

wenger_client_sec:
  file.managed:
    - name: {{ wenger_dir }}/conf/client.security.properties
    - source: salt://wenger/files/client_sec.jinja
    - user: {{ wenger_user }}
    - group: {{ wenger_group }}
    - mode: 644
    - template: jinja
    - defaults:
        keystore: {{ wenger_dir }}/certs/blank.keystore
        keystore_pw: {{ kafka_keystore_pw }}
        truststore: {{ wenger_dir }}/certs/tomcat.truststore
        truststore_pw: {{ kafka_truststore_pw }}

wenger_service_props:
  file.managed:
    - name: {{ wenger_dir }}/conf/ServiceConfigurationClient.properties
    - source: salt://wenger/files/ServiceConfigurationClient.jinja
    - user: {{ wenger_user }}
    - group: {{ wenger_group }}
    - mode: 644
    - template: jinja
    - defaults:
        zk_quorum: {{ zk_quorum }}

wenger_sh:
  file.managed:
    - name: {{ wenger_dir }}/sbin/wenger.sh
    - source: salt://wenger/files/wenger_sh.jinja
    - user: {{ wenger_user }}
    - group: {{ wenger_group }}
    - mode: 755
    - template: jinja
    - defaults:
        keystore: {{ keystore }}
        keystore_pw: {{ keystore_pw }}
        truststore: {{ truststore }}
        truststore_pw: {{ truststore_pw }}
        provider_vmargs: {{ provider_vmargs }}
        
