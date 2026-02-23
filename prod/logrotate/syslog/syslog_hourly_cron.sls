syslog_hourly_cron:
  cron.present:
    - name: /sbin/logrotate /etc/logrotate.d/syslog
    - user: root
    - special: '@hourly'
