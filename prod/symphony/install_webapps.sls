{% from 'common/env_vars.sls' import env,pod_config,stype,public_pod,pod_defaults %}
{% from 'tomcat/inc.sls' import rpm_webapp_prefix,rpm_webclient_prefix %}
{% from 'symphony/repos.sls' import webapps_repo %}
{% from 'symphony/rpms.sls' import webapps_list,webclients_list,
                                   webapps_xtra_remove_list %}
{% from 'symphony/vers.sls' import sbe_vers,
                                   sfe_admin_vers,sfe_login_vers,sfe_client_vers,
                                   dir_schema_vers,
                                   sbe_install_latest,sfe_install_latest %}


{% set tomcat_dir = '/opt/tomcat' %}
{% set cecs_dir = tomcat_dir + '/symphony_cecs' %}
{% set install_ib_remediation = salt['grains.get']('install_ib_remediation', True) %}
{% set install_firehose = salt['grains.get']('install_firehose', True) %}
{% set install_keymanager = salt['pillar.get'](pod_defaults + ':install_keymanager', True) %}
{% set install_keymanager = salt['pillar.get'](pod_config + ':install_keymanager', install_keymanager) %}

{% if stype == 'tomcat' or 'tomcat' in stype %}
symphony_install_firehose_value:
  cmd.run:
    - name: echo "fire_value:"" {{ install_firehose }}"

symphony_install_webapps_test_webapps_list:
  cmd.run:
    - name: echo "webapps_list:"" {{ webapps_list }}"

symphony_install_webapps_test1:
  cmd.run:
    - name: echo "install_webapps repo is {{ webapps_repo }}"

symphony_install_webapps_test2:
  cmd.run:
    - name: echo "rpm_webapp_prefix:"" {{ rpm_webapp_prefix }}"

symphony_install_webapps_test3:
  cmd.run:
    - name: echo "sbe_vers:"" {{ sbe_vers }}"

symphony_install_webapps_test4:
  cmd.run:
    - name: echo "sbe_install_latest:"" {{ sbe_install_latest }}"

symphony_session_props:
  file.managed:
    - name: /data/tomcat/config/symphonysession.properties
    - source: salt://symphony/files/symphonysession_props.jinja
    - user: tomcat
    - group: tomcat
    - mode: 644
    - template: jinja
    - defaults:
        keys_path: 'conf/symphonysession.keys'
        exp_hours: 336

{% if sbe_install_latest == 'True' or sbe_install_latest == True %} #{
{### latest versions ############################################}
{% for app in webapps_list %}
symphony_install_webapps_{{ app }}:
  pkg.latest:
    - fromrepo: {{ webapps_repo }}
    - pkgs:
      - {{ rpm_webapp_prefix }}{{ app }}
{% endfor %}

symphony_install_sharedlibs:
  pkg.latest:
    - name: symphony-shared-libs
    - fromrepo: {{ webapps_repo }}
    - pkgs:
      - symphony-shared-libs

{% else %}
{### fixed versions ###########################################}
{% for app in webapps_list %}
symphony_install_webapps_vers_{{ app }}:
  pkg.installed:
    - fromrepo: {{ webapps_repo }}
    - pkgs:
      - {{ rpm_webapp_prefix }}{{ app }}: {{ sbe_vers }}
{% endfor %}

symphony_install_sharedlibs_vers:
  pkg.installed:
    - fromrepo: {{ webapps_repo }}
    - pkgs:
      - symphony-shared-libs: {{ sbe_vers }}

{% endif %} #}

symphony_install_saved_cecs_property_file:
  cmd.run:
    - name: cp -p {{ cecs_dir }}/configuration.properties.rpmsave {{ cecs_dir }}/configuration.properties
    - unless: test ! -e {{ cecs_dir }}/configuration.properties.rpmsave
    - runas: tomcat

{### REQUIRED because rpm install jolokia won't push jolokia.war to #}
{### /opt/tomcat/monitorApps unless force reinstall it #}
{### refresh=True only refresh package on the minion itself. It doesn't #}
{### re-provision the requird file to where it suppose to go #}
symphony_uninstall_jolokia:
  pkg.removed:
    - name: jolokia

symphony_install_jolokia:
  pkg.latest:
    - fromrepo: symphony_es_monitoring_tools
    - pkgs:
      - jolokia

{% if install_ib_remediation == True %}
{% if sbe_install_latest == 'True' or sbe_install_latest == True %}
symphony_install_infobarrier_remediation:
  pkg.latest:
    - fromrepo: {{ webapps_repo }}
    - pkgs:
      - {{ rpm_webapp_prefix }}infobarrier-remediation
{% else %}
symphony_install_infobarrier_remediation_vers:
  pkg.installed:
    - fromrepo: {{ webapps_repo }}
    - pkgs:
      - {{ rpm_webapp_prefix }}infobarrier-remediation: {{sbe_vers}}
{% endif %}
{% endif %}

{% if install_firehose == True %}
{% if sbe_install_latest == 'True' or sbe_install_latest == True %}
symphony_install_firehose:
  pkg.latest:
    - fromrepo: {{ webapps_repo }}
    - pkgs:
      - {{ rpm_webapp_prefix }}firehose
{% else %}
symphony_install_firehose_vers:
  pkg.installed:
    - fromrepo: {{ webapps_repo }}
    - pkgs:
      - {{ rpm_webapp_prefix }}firehose: {{sbe_vers}}
{% endif %}
{% endif %}

{% if ( stype == 'sftp' or 'sftp' in stype ) and not public_pod and install_keymanager %}
{% if sbe_install_latest == 'True' %} #{
symphony_install_ceservice:
  pkg.latest:
    - fromrepo: {{ webapps_repo }}
    - pkgs:
      - {{ rpm_webapp_prefix }}ceservice
{% else %}
symphony_install_ceservice_vers:
  pkg.installed:
    - fromrepo: {{ webapps_repo }}
    - pkgs:
      - {{ rpm_webapp_prefix }}ceservice: {{ sbe_vers }}
{% endif %} #}
{% endif %}
{% endif %}
