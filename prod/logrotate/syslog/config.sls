logrotate_config_syslog:
  file.managed:
    - name: /etc/logrotate.d/syslog
    - source: salt://logrotate/files/syslog.jinja
    - template: jinja
