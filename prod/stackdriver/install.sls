#----------------------------------------------------------------------------
# Import Stackdriver Account Configs
#----------------------------------------------------------------------------

{%
  from 'stackdriver/files/common_vars.jinja' import
    stype,
    with context
%}

{% if stype == 'nginx' or 'nginx' in stype or stype == 'tomcat' or 'tomcat' in stype %}

{%
  from 'stackdriver/files/common_vars.jinja' import
    repo_base_url,
    services_repo,
    base_repo
    with context
%}


#----------------------------------------------------------------------------
# Install Stackdriver package
#----------------------------------------------------------------------------

symphony_services:
  pkgrepo.managed:
    - humanname: Symphony Artifactory - Services
    - baseurl: {{ repo_base_url }}/artifactory/simple/services/
    - gpgcheck: 0

symphony_services_repo_perms:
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
    - name: google-fluentd
    - fromrepo: {{ services_repo }}


#----------------------------------------------------------------------------
# Install Additional packages
#----------------------------------------------------------------------------
/tmp/setup_stackdriver.sh:
  file.managed:
    - source: salt://stackdriver/files/setup_stackdriver.sh
    - user: root
    - group: root
    - mode: 644

google_fluentd_plugins_install:
  cmd.script:
    - require:
        - file: /tmp/setup_stackdriver.sh
    - source: salt://stackdriver/files/setup_stackdriver.sh
    - user: root
    - group: root
    - shell: /bin/bash

{% endif -%}
