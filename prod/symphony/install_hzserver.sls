{% from 'common/env_vars.sls' import env,pod_config,stype,public_pod %}
{% from 'symphony/repos.sls' import webapps_repo %}
{% from 'symphony/rpms.sls' import webapps_list,webclients_list,
                                   webapps_xtra_remove_list %}
{% from 'symphony/vers.sls' import sbe_vers,
                                   sfe_admin_vers,sfe_login_vers,sfe_client_vers,
                                   dir_schema_vers,
                                   hz_vers,
                                   sbe_install_latest,sfe_install_latest %}


{% set tomcat_dir = '/opt/tomcat' %}
{% set install_hz_server = salt['grains.get']('hz_server', False) %}


symphony_install_webapps_test1:
  cmd.run:
    - name: echo "install_webapps repo is {{ webapps_repo }}"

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


{%if install_hz_server == True %}

symphony_install_jolokia:
  pkg.latest:
    - fromrepo: symphony_es_monitoring_tools
    - pkgs:
      - jolokia

{% if sbe_install_latest == 'True' or sbe_install_latest == True %} #{
{### latest versions ############################################}
symphony_install_sharedlibs:
  pkg.latest:
    - name: symphony-shared-libs
    - fromrepo: {{ webapps_repo }}
    - pkgs:
      - symphony-shared-libs

symphony_install_hazelcast_server_vers:
  pkg.latest:
    - name: symphony-shared-hazelcast-server
    - fromrepo: {{ webapps_repo }}
    - pkgs:
      - symphony-shared-hazelcast-server

#}

{% else %} #{
symphony_install_sharedlibs_vers:
  pkg.installed:
    - fromrepo: {{ webapps_repo }}
    - pkgs:
      - symphony-shared-libs: {{ sbe_vers }}

symphony_install_hazelcast_server_vers:
  pkg.installed:
    - fromrepo: {{ webapps_repo }}
    - pkgs:
      - symphony-shared-hazelcast-server: {{ hz_vers }}

#}

{% endif %}
{% endif %}
