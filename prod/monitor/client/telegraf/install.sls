{% from 'monitor/common/inc.sls' import telegraf_enable -%}
{% if telegraf_enable %}
{% from 'monitor/client/telegraf/templates/inc.sls' import telegraf_version, db_component_user %}

monitoring_telegraf_install:
  pkg.installed:
    - name: telegraf
    - version: {{ telegraf_version }}
    - fromrepo: 'symphony_services'

monitoring_telegraf_enable:
  service.running:
    - name: telegraf
    - enable: False

/data/telegraf/log:
  file.directory:
    - makedirs: True
    - user: {{ db_component_user }}
    - group: {{ db_component_user }}
    - recurse:
      - user
      - group

/etc/telegraf/telegraf.conf:
  file.managed:
    - source: salt://monitor/client/telegraf/templates/telegraf.jinja
    - makedirs: True
    - user: {{ db_component_user }}
    - group: {{ db_component_user }}
    - mode: 0644
    - template: jinja

/usr/lib/systemd/system/telegraf.service:
   file.managed:
     - source: salt://monitor/client/telegraf/templates/telegraf_service.jinja
     - makedirs: True
     - user: root
     - group: root
     - mode: 0644
     - template: jinja

telegraf_systemd_daemon_reload:
  cmd.run:
    - name: systemctl daemon-reload

monitoring_telegraf_watch_files:
  service.running:
    - name: telegraf
    - full_restart: True
    - watch:
      - file: /etc/telegraf/telegraf.conf
{% endif %}
