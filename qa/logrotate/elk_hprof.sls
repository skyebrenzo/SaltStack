logrotate_elk_hprof:
  file.managed:
    - name: /etc/logrotate.d/elk_hprof
    - mode: 644
    - source: salt://logrotate/files/elk_hprof.jinja
    - template: jinja
