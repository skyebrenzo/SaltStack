{% from 'symphony/repos.sls' import services_repo %}
{% from 'common/env_vars.sls' import stype, hostname -%}
{% if stype == 'influxdb' or 'influxdb' in stype -%}

install_influxdb:
  pkg.installed:
    - name: influxdb
    - version: 0:1.3.2-1
    - fromrepo: symphony_services

install_chronograf:
  pkg.installed:
    - name: chronograf
    - version: 0:1.3.6.1-1
    - fromrepo: symphony_services
  service.running:
    - name: chronograf

/etc/influxdb/influxdb.conf:
  file.managed:
    - source: salt://monitor/server/influxdb/files/influxdb.conf
    - makedirs: True
    - user: root
    - group: root
    - mode: 0644
    - template: jinja

/data/influxdb/:
    file.directory:
    - user: influxdb
    - group: influxdb
    - dir_mode: 755
    - file_mode: 644
    - recurse:
        - user
        - group
        - mode

#for WAL to inprove performance
/data1/influxdb/:
    file.directory:
    - user: influxdb
    - group: influxdb
    - dir_mode: 755
    - file_mode: 644
    - recurse:
        - user
        - group
        - mode

influxdb__service:
  service.running:
    - name: influxdb
    - enable: True
    - watch:
      - file: /etc/influxdb/influxdb.conf
{% endif -%}
