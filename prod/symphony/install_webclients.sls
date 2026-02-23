{% from 'common/env_vars.sls' import env,stype %}
{% from 'tomcat/inc.sls' import rpm_webapp_prefix,rpm_webclient_prefix %}
{% from 'symphony/repos.sls' import webclients_repo %}
{% from 'symphony/rpms.sls' import webapps_list,
                                   webapps_xtra_remove_list %}
{% from 'symphony/vers.sls' import sbe_vers,
                                   sfe_admin_vers,sfe_login_vers,sfe_client_vers,sfe_embedded_vers,sfe_popout_vers,
                                   dir_schema_vers,
                                   sbe_install_latest, sfe_install_latest %}

{% if stype == 'tomcat' or 'tomcat' in stype %}

symphony_install_webclients_test1:
  cmd.run:
    - name: echo "install_webclients repo is {{ webclients_repo }}"

symphony_install_webclients_test2:
  cmd.run:
    - name: echo "rpm is {{ rpm_webclient_prefix }}admin:"" {{ sfe_admin_vers }}"

symphony_install_webclients_test3:
  cmd.run:
    - name: echo "rpm is {{ rpm_webclient_prefix }}login:"" {{ sfe_login_vers }}"

symphony_install_webclients_test4:
  cmd.run:
    - name: echo "rpm is {{ rpm_webclient_prefix }}client:"" {{ sfe_client_vers }}"

symphony_install_webclients_test7:
  cmd.run:
    - name: echo "rpm is {{ rpm_webclient_prefix }}embedded-chat:"" {{ sfe_embedded_vers }}"

symphony_install_webclients_test8:
  cmd.run:
    - name: echo "rpm is {{ rpm_webclient_prefix }}popout:"" {{ sfe_popout_vers }}"

symphony_install_webclients_test6:
  cmd.run:
    - name: echo "sfe_install_latest:"" {{ sfe_install_latest }}"


{% if sfe_install_latest == True or sfe_install_latest == 'True' or
      sfe_admin_vers is not defined or sfe_admin_vers == '' %}
{### latest versions ############################################}
symphony_install_admin:
  pkg.latest:
    - fromrepo: {{ webclients_repo }}
    - pkgs:
      - {{ rpm_webclient_prefix }}admin
{% else %}
{### fixed versions ###########################################}
symphony_install_admin_vers:
  pkg.installed:
    - fromrepo: {{ webclients_repo }}
    - pkgs:
      - {{ rpm_webclient_prefix }}admin: {{ sfe_admin_vers }}
{% endif %}


{% if sfe_install_latest == True or sfe_install_latest == 'True' or
      sfe_login_vers is not defined or sfe_login_vers == '' %}
{### latest versions ############################################}
symphony_install_login:
  pkg.latest:
    - fromrepo: {{ webclients_repo }}
    - pkgs:
      - {{ rpm_webclient_prefix }}login
{% else %}
{### fixed versions ###########################################}
symphony_install_login_vers:
  pkg.installed:
    - fromrepo: {{ webclients_repo }}
    - pkgs:
      - {{ rpm_webclient_prefix }}login: {{ sfe_login_vers }}
{% endif %}


{% if sfe_install_latest == True or sfe_install_latest == 'True' or
      sfe_client_vers is not defined or sfe_client_vers == '' %}
{### latest versions ############################################}
symphony_install_client:
  pkg.latest:
    - fromrepo: {{ webclients_repo }}
    - pkgs:
      - {{ rpm_webclient_prefix }}client
{% else %}
{### fixed versions ###########################################}
symphony_install_client_vers:
  pkg.installed:
    - fromrepo: {{ webclients_repo }}
    - pkgs:
      - {{ rpm_webclient_prefix }}client: {{ sfe_client_vers }}
{% endif %}


{% if sfe_install_latest == True or sfe_install_latest == 'True' or
      sfe_embedded_vers is not defined or sfe_embedded_vers == '' %}
{### latest versions ############################################}
symphony_install_embedded:
  pkg.latest:
    - fromrepo: {{ webclients_repo }}
    - pkgs:
      - {{ rpm_webclient_prefix }}embedded-chat
{% else %}
{### fixed versions ###########################################}
symphony_install_embedded_vers:
  pkg.installed:
    - fromrepo: {{ webclients_repo }}
    - pkgs:
      - {{ rpm_webclient_prefix }}embedded-chat: {{ sfe_embedded_vers }}
{% endif %}


{% if sfe_install_latest == True or sfe_install_latest == 'True' or
      sfe_popout_vers is not defined or sfe_popout_vers == '' %}
{### latest versions ############################################}
symphony_install_popout:
  pkg.latest:
    - fromrepo: {{ webclients_repo }}
    - pkgs:
      - {{ rpm_webclient_prefix }}popout
{% else %}
{### fixed versions ###########################################}
symphony_install_popout_vers:
  pkg.installed:
    - fromrepo: {{ webclients_repo }}
    - pkgs:
      - {{ rpm_webclient_prefix }}popout: {{ sfe_popout_vers }}
{% endif %}

{% endif %}

