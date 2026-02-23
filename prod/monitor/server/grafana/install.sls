{% from 'common/env_vars.sls' import stype, hostname -%}
{% if stype == 'grafana' or 'grafana' in stype -%}
grafana:
  pkg.installed:
    - name: grafana
    - version: 0:4.4.3-1
  service.running:
    - name: grafana-server
    - enable: True
    - watch:
      - pkg: grafana
      - file: /etc/grafana/grafana.ini

/etc/grafana/grafana.ini:
  file.managed:
    - source: salt://monitor/server/grafana/files/grafana.ini
    - makedirs: True
    - user: root
    - group: root
    - mode: 0644
    - listen_in:
      - service: grafana-server
{% endif -%}

