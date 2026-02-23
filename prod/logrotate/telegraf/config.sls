
logrotate_config_telegraf:
  file.managed:
    - name: /etc/logrotate.d/telegraf
    - source: salt://logrotate/files/telegraf.jinja
    - template: jinja
