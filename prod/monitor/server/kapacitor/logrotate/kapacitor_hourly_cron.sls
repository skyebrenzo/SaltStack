kapacitor_hourly_cron:
  cron.present:
    - name: /sbin/logrotate /etc/logrotate.d/kapacitor
    - user: root
    - special: '@hourly'
