{% from 'common/env_vars.sls' import stype, hostname -%}
{% if stype == 'monitor-server' or 'monitor-server' in stype -%}
{% from 'monitor/common/inc.sls' import cert_path -%}

#fpm -s gem -t rpm -x "*build_info" -x "*doc" redphone
install_redphone_gem:
  pkg.installed:
    - fromrepo: symphony_services
    - pkgs:
      - symphony-es-json: 0:2.1.0-29
      - symphony-es-redphone: 0:0.0.6-29

install_pagerduty_gem:
  pkg.installed:
    - fromrepo: symphony_services
    - pkgs:
      - symphony-es-pagerduty: 0:2.1.0-29

/opt/sensu/embedded:
  file.directory:
    - user: sensu
    - group: sensu
    - mode: 755
    - recurse:
      - user
      - group
      - mode

{# new handler for pagerduty -#}
create_handlers_directory:
  file.directory:
  - name: /etc/sensu/handlers
  - makedirs: True

/etc/sensu/handlers/handler-pagerduty.rb:
    file.managed:
    - source: salt://monitor/server/sensu/pagerduty/files/handler-pagerduty.rb
    - user: root
    - group: root
    - mode: 0655

/etc/sensu/handlers/handler-mailer.rb:
    file.managed:
    - source: salt://monitor/server/sensu/pagerduty/files/handler-mailer.rb
    - user: root
    - group: root
    - mode: 0655

/etc/sensu/handlers/handler-mailer-rtc.rb:
    file.managed:
    - source: salt://monitor/server/sensu/pagerduty/files/handler-mailer-rtc.rb
    - user: root
    - group: root
    - mode: 0655

/etc/sensu/handlers/handler-sensu.rb:
    file.managed:
    - source: salt://monitor/server/sensu/pagerduty/files/handler-sensu.rb
    - user: root
    - group: root
    - mode: 0655

create_handler_file_for_pagerduty:
  file.managed:
    - name: /etc/sensu/conf.d/handlers.json
    - source: salt://monitor/server/sensu/pagerduty/templates/handlers.jinja
    - makedirs: True
    - user: root
    - group: root
    - mode: 0644
    - template: jinja
    - listen_in:
      - service: sensu-server
      - service: sensu-api

copy_pagerduty_handler_api_key:
  file.managed:
    - name: /etc/sensu/conf.d/handler-pagerduty.json
    - source: {{ cert_path }}/handler-pagerduty.json
    - makedirs: True
    - user: root
    - group: root
    - mode: 0644

{% endif -%}