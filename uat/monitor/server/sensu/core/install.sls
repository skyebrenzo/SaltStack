{% from 'common/env_vars.sls' import stype, hostname -%}
{% if stype == 'monitor-server' or 'monitor-server' in stype -%}
{% from 'monitor/common/inc.sls' import cert_path -%}

sensu_dependencies:
  pkg.installed:
    - pkgs:
      - redhat-lsb: 4.1-27.el7.centos.1

sensu-package:
  pkg.installed:
    - name: sensu
    - version: 1:1.2.0-1.el7
    - fromrepo: symphony_services
    - listen_in:
      - service: sensu-server
      - service: sensu-api
      - service: sensu-client

remove_system_profile_extension:
  file.absent:
    - name: /etc/sensu/extensions/system_profile.rb

/etc/default/sensu:
  file.managed:
  - source: salt://monitor/common/files/etc-default-sensu
  - user: root
  - group: root
  - mode: 0644
  - force: true
  - require:
    - pkg: sensu-package
  - listen_in:
    - service: sensu-server

sensu_path_ruby:
  file.managed:
    - name: /etc/profile.d/sensu.sh
    - template: jinja
    - source: salt://monitor/server/sensu/files/sensu.sh
    - user: root
    - group: root
    - mode: 0755
    - listen_in:
      - service: sensu-server
      - service: sensu-client
      - service: sensu-api

/etc/sensu/conf.d/api.json:
  file.managed:
    - source: salt://monitor/server/sensu/core/templates/api.jinja
    - makedirs: True
    - user: root
    - group: root
    - mode: 0644
    - template: jinja
    - listen_in:
      - service: sensu-server
      - service: sensu-client
      - service: sensu-api

sensu_rmq_ssl_cert:
  file.managed:
    - name: /etc/sensu/ssl/cert.pem
    - source: {{ cert_path }}/client-cert.pem
    - makedirs: True
    - user: root
    - group: root
    - mode: 0644
    - listen_in:
      - service: sensu-server
      - service: sensu-client
      - service: sensu-api

sensu_rmq_ssl_key:
  file.managed:
    - name: /etc/sensu/ssl/key.pem
    - source: {{ cert_path }}/client-key.pem
    - makedirs: True
    - user: root
    - group: root
    - mode: 0644
    - listen_in:
      - service: sensu-server
      - service: sensu-client
      - service: sensu-api

/etc/sensu/conf.d/aws.json:
  file.managed:
    - source: salt://monitor/server/sensu/core/templates/aws.jinja
    - makedirs: True
    - user: root
    - group: root
    - mode: 0644
    - template: jinja
    - listen_in:
      - service: sensu-server
      - service: sensu-client
      - service: sensu-api

/etc/boto.cfg:
  file.managed:
    - source: salt://monitor/server/sensu/core/templates/boto.jinja
    - user: root
    - group: root
    - mode: 0644
    - template: jinja
    - listen_in:
      - service: sensu-api

copy_conf_files:
  file.recurse:
    - name: /etc/sensu/conf.d
    - source: salt://monitor/server/sensu/core/files
    - maxdepth: 0
    - user: root
    - group: root
    - file_mode: 0644
    - listen_in:
      - service: sensu-server
      - service: sensu-client
      - service: sensu-api

sensu_copy_checks:
  file.recurse:
    - name: /etc/sensu/conf.d
    - source: salt://monitor/server/sensu/files/checks
    - user: root
    - group: root
    - file_mode: 0644
    - listen_in:
      - service: sensu-server
      - service: sensu-client
      - service: sensu-api

sensu_copy_remediation_checks:
  file.recurse:
    - name: /etc/sensu/conf.d
    - source: salt://monitor/server/sensu/files/remediation
    - user: root
    - group: root
    - file_mode: 0644
    - listen_in:
      - service: sensu-server
      - service: sensu-client
      - service: sensu-api

sensu_copy_checks_esauto:
  file.recurse:
    - name: /etc/sensu/conf.d
    - source: salt://monitor/server/sensu/files/checks_esauto
    - user: root
    - group: root
    - file_mode: 0644
    - listen_in:
      - service: sensu-server
      - service: sensu-client
      - service: sensu-api

/etc/sensu/conf.d/network-checks.json:
  file.managed:
    - source: salt://monitor/server/sensu/templates/checks/network-sensu.jinja
    - makedirs: True
    - user: root
    - group: root
    - mode: 0644
    - template: jinja
    - listen_in:
      - service: sensu-server
      - service: sensu-client
      - service: sensu-api

/etc/sensu/conf.d/os-checks.json:
  file.managed:
    - source: salt://monitor/server/sensu/templates/checks/os-sensu.jinja
    - makedirs: True
    - user: root
    - group: root
    - mode: 0644
    - template: jinja
    - listen_in:
      - service: sensu-server
      - service: sensu-client
      - service: sensu-api

/etc/sensu/conf.d/service-checks.json:
  file.managed:
    - source: salt://monitor/server/sensu/templates/checks/service-sensu.jinja
    - makedirs: True
    - user: root
    - group: root
    - mode: 0644
    - template: jinja
    - listen_in:
      - service: sensu-server
      - service: sensu-client
      - service: sensu-api

/etc/sensu/conf.d/service-integration-checks.json:
  file.managed:
    - source: salt://monitor/server/sensu/templates/checks/service_integration-sensu.jinja
    - makedirs: True
    - user: root
    - group: root
    - mode: 0644
    - template: jinja
    - listen_in:
      - service: sensu-server
      - service: sensu-client
      - service: sensu-api

/etc/sensu/conf.d/application-checks.json:
  file.managed:
    - source: salt://monitor/server/sensu/templates/checks/application-sensu.jinja
    - makedirs: True
    - user: root
    - group: root
    - mode: 0644
    - template: jinja
    - listen_in:
        - service: sensu-server
        - service: sensu-client
        - service: sensu-api

/etc/sensu/conf.d/remediation-checks.json:
  file.managed:
    - source: salt://monitor/server/sensu/templates/checks/remediation-sensu.jinja
    - makedirs: True
    - user: root
    - group: root
    - mode: 0644
    - template: jinja
    - listen_in:
      - service: sensu-server
      - service: sensu-client
      - service: sensu-api

/etc/sensu/conf.d/rabbitmq.json:
  file.managed:
    - source: salt://monitor/server/sensu/core/templates/rabbitmq.jinja
    - makedirs: True
    - user: root
    - group: root
    - mode: 0644
    - template: jinja
    - listen_in:
      - service: sensu-server
      - service: sensu-client
      - service: sensu-api

{#  install the default handler -#}
create_default_handler_file:
  file.managed:
  - name: /etc/sensu/conf.d/handlers.json
  - source: salt://monitor/server/sensu/core/templates/handlers.jinja
  - makedirs: True
  - user: root
  - group: root
  - mode: 0644
  - template: jinja
  - listen_in:
    - service: sensu-server
    - service: sensu-client
    - service: sensu-api

sensu_remove_container-manager_check:
  file.absent:
    - name: /etc/sensu/conf.d/container-manager.json

sensu_remove_obsolete_checks:
  file.absent:
    - name: /etc/sensu/conf.d/tomcat.json

sensu-server:
  service.running:
    - enable: True

sensu-api:
  service.running:
    - enable: True

sensu-client:
  service.running:
    - enable: True

{%  endif -%}
