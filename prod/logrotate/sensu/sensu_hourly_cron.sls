sensu_hourly_cron:
  cron.present:
    - name: /sbin/logrotate /etc/logrotate.d/sensu
    - user: root
    - special: '@hourly'
