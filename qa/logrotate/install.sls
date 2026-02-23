logrotate_install:
  pkg.installed:
    - name: logrotate

logrotate_copy_to_hourly:
  file.managed:
    - name: /etc/cron.hourly/logrotate
    - source: salt://logrotate/files/logrotate
    - preserve: True
    - force: True
    - mode: 755

logrotate_remove_from_daily:
  file.absent:
    - name: /etc/cron.daily/logrotate
