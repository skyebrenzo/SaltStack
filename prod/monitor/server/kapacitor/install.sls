{% from 'symphony/repos.sls' import services_repo %}
{% from 'common/env_vars.sls' import stype, hostname -%}
{% if stype == 'influxdb' or 'influxdb' in stype -%}

install_kapacitor:
  pkg.installed:
    - name: kapacitor
    - version: 0:1.3.1-1
    - fromrepo: symphony_services

/etc/kapacitor/kapacitor.conf:
  file.managed:
    - source: salt://monitor/server/kapacitor/files/kapacitor.jinja
    - makedirs: True
    - user: root
    - group: root
    - mode: 0644
    - template: jinja

/data/kapacitor/:
    file.directory:
    - user: kapacitor
    - group: kapacitor
    - dir_mode: 755
    - file_mode: 644
    - recurse:
        - user
        - group
        - mode

#for WAL to inprove performance
/data1/kapacitor/:
    file.directory:
    - user: kapacitor
    - group: kapacitor
    - dir_mode: 755
    - file_mode: 644
    - recurse:
        - user
        - group
        - mode

kapacitor__service:
  service.running:
    - name: kapacitor
    - enable: True
    - watch:
      - file: /etc/kapacitor/kapacitor.conf
{% endif -%}