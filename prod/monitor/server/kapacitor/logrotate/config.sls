
logrotate_config_kapacitor:
  file.managed:
    - name: /etc/logrotate.d/kapacitor
    - source: salt://monitor/server/kapacitor/logrotate/kapacitor.jinja
    - template: jinja
