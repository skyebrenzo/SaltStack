{% from 'common/env_vars.sls' import stype, hostname, env -%}
{% if stype == 'monitor-server' or 'monitor-server' in stype -%}
uchiwa:
  pkg.installed:
    - name: uchiwa
    - version: 1:1.1.1-1
    - fromrepo: symphony_services
  service.running:
    - enable: True
    - watch:
      - pkg: uchiwa
      - file: /etc/sensu/uchiwa.json

mon_serv_uch_add_fav_icon:
  file.managed:
    - name: /opt/uchiwa/src/public/favicon.png
    - source: salt://monitor/server/sensu/uchiwa/files/favicon-16x16.png
    - makedirs: True
    - user: root
    - group: root
    - mode: 0644

/etc/sensu/uchiwa.json:
  file.managed:
    - source: salt://monitor/server/sensu/uchiwa/templates/uchiwa.jinja
    - makedirs: True
    - user: root
    - group: root
    - mode: 0644
    - template: jinja

uchiwa_symphony_install_cert:
  file.recurse:
    - name: /etc/sensu/ssl
    - source: salt://_a_binaries/certs/sym_infra_{{env}}_wildcard4
    - user: sensu
    - group: sensu
    - file_mode: 0644
{% endif -%}
