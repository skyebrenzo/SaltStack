{% from 'common/env_vars.sls' import stype -%}
{% if stype == 'monitor-server' or 'monitor-server' in stype -%}

{% from 'monitor/common/inc.sls' import cert_path, sensu_rabbit_password -%}

rabbit_dependencies:
  pkg.installed:
    - pkgs:
      - socat: 1.7.3.2-2.el7

rabbitmq-server:
  pkg.installed:
    - name: rabbitmq-server
    - version: 0:3.6.9-1.el7
    - fromrepo: symphony_services
  service.running:
    - enable: True
    - watch:
      - pkg: rabbitmq-server
      - file: /etc/rabbitmq/ssl/cacert.pem
      - file: /etc/rabbitmq/ssl/cert.pem
      - file: /etc/rabbitmq/ssl/key.pem
      - file: /etc/rabbitmq/rabbitmq.config

rabbitmq_vhost_patch:
  file.managed:
    - name: /usr/lib/python2.7/site-packages/salt/states/rabbitmq_vhost.py
    - source: salt://monitor/server/sensu/rabbitmq/files/rabbitmq_vhost.py

rabbitmq_vhost_sensu:
  rabbitmq_vhost.present:
    - name: /sensu
    - require:
      - service: rabbitmq-server

rabbitmq_user_sensu:
  rabbitmq_user.present:
    - name: sensu
    - password: {{ sensu_rabbit_password }}
    - force: True
    - perms:
      - '/sensu':
        - '.*'
        - '.*'
        - '.*'
    - require:
      - service: rabbitmq-server

rabbitmq_management:
  rabbitmq_plugin.enabled: []

/etc/rabbitmq/ssl/cacert.pem:
  file.managed:
    - source: {{ cert_path }}/cacert.pem
    - makedirs: True
    - user: root
    - group: root
    - mode: 0644

/etc/rabbitmq/ssl/cert.pem:
  file.managed:
    - source: {{ cert_path }}/server-cert.pem
    - makedirs: True
    - user: root
    - group: root
    - mode: 0644

/etc/rabbitmq/ssl/key.pem:
  file.managed:
    - source: {{ cert_path }}/server-key.pem
    - makedirs: True
    - user: root
    - group: root
    - mode: 0644

/etc/rabbitmq/rabbitmq.config:
  file.managed:
    - source: salt://monitor/server/sensu/rabbitmq/files/rabbitmq.config
    - makedirs: True
    - user: root
    - group: root
    - mode: 0644

{%  endif -%}
