#----------------------------------------------------------------------------
# Import Stackdriver Account Configs
#----------------------------------------------------------------------------

{%
  from 'monitor/client/fluentd/common/common_vars.jinja' import
    stype,
    with context
%}

{% if stype == 'nginx' or 'nginx' in stype or stype == 'tomcat' or 'tomcat' in stype or stype == 'ensrapi' or 'ensrapi' in stype or stype == 'ensds' or 'ensds' in stype %}

{%
  from 'monitor/client/fluentd/common/common_vars.jinja' import
    repo_base_url,
    services_repo,
    base_repo
    with context
%}


#----------------------------------------------------------------------------
# Install Stackdriver package
#----------------------------------------------------------------------------

symphony_services_stackdriver:
  pkgrepo.managed:
    - humanname: Symphony Artifactory - Services
    - baseurl: {{ repo_base_url }}/artifactory/simple/services/
    - gpgcheck: 0

symphony_services_repo_perms_stackdriver:
  file.managed:
    - name: /etc/yum.repos.d/symphony_services.repo
    - user: root
    - group: root
    - mode: 640

google_fluentd_dependency_install:
  pkg.installed:
    - name: redhat-lsb-core

google_fluentd_install:
  pkg.installed:
    - fromrepo: {{ services_repo }}
    - pkgs:
      - google-fluentd
      - symphony-es-google-fluentd

#----------------------------------------------------------------------------
# Setup google-fluentd directories
#----------------------------------------------------------------------------
google_fluentd_mkdir_pos:
  cmd.run:
    - name: mkdir -p /var/lib/google-fluentd/pos/

google_fluentd_mkdir_buffer:
  cmd.run:
    - name: mkdir -p /etc/google-fluentd/buffer/

{% endif -%}
