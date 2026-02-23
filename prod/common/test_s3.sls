{% from 'common/env_vars.sls' import env, hostname, domain, old_pod, pod_region, public_pod,
                                     pod_name, pod_region, pod_defaults, pod_config, client_short,
                                     hostname_vers, hostname_prefix, public_pod, symphony_vers %}
{% from 'symphony/vers.sls' import sbe_vers, sfe_admin_vers, sfe_login_vers, sfe_client_vers %}
{% from 'symphony/rpms.sls' import all_webapps_list %}

{% from 'infra/security/assets/inc.sls' import security_apps_dir %}

{% set pillar_env = salt['pillar.get']('env', '') %}
{% set grains_env = salt['grains.get']('env', '') %}

{% set user = 'centos' %}
{% set group = 'centos' %}

common_test_s3_starting:
  cmd.run:
    - name: "echo starting..."

common_test_s3_test_dir:
  file.directory:
    - name: /data/tmp/test_s3
    - user: {{ user }}
    - group: {{ group }}
    - dir_mode: 755
    - file_mode: 644
    - makedirs: True

common_test_s3_install_tomcat_cert_abin:
  file.managed:
    - name: /data/tmp/test_s3/tomcat.keystore
    - source: salt://_a_binaries/certs/symphony.com3/tomcat/symphony_self_signed_wildcard.jks
    - user: {{ user }}
    - group: {{ group }}
    - mode: 400

common_test_s3_install_tomcat_cert:
  file.managed:
    - name: /data/tmp/test_s3/tomcat_s3.keystore
    - source: s3://dev-salt-ause1-files/certs/symphony.com3/tomcat/symphony_self_signed_wildcard.jks
    - user: {{ user }}
    - group: {{ group }}
    - mode: 400
    - skip_verify: True

common_test_s3_install_cert_chain:
  file.managed:
    - name: /data/tmp/test_s3/symphony-public-chain.pem
    - source: s3://dev-salt-ause1-files/certs/symphony.com3/symphony-public-chain.pem
    - user: {{ user }}
    - group: {{ group }}
    - mode: 400
    - skip_verify: True

common_test_s3_stopping:
  cmd.run:
    - name: "echo stopping..."
