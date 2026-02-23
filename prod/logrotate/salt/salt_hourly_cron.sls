salt_hourly_cron:
  cron.present:
    - name: /sbin/logrotate /etc/logrotate.d/salt
    - user: root
    - special: '@hourly'
