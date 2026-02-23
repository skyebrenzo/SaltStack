telegraf_hourly_cron:
  cron.present:
    - name: /sbin/logrotate /etc/logrotate.d/telegraf
    - user: root
    - special: '@hourly'
