logrotate_config_clean_retention:
  file.managed:
    - name: /data/bin/clean_retention.sh
    - mode: 644
    - source: salt://logrotate/files/clean_retention.jinja
    - template: jinja

sh /data/bin/clean_retention.sh:
  cron.present:
    - user: root
    - minute: 5
    - hour: 15

