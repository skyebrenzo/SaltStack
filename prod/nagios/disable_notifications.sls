enable_notifications:
  cmd.run:
    - name: |
        now=`date +%s`
        echo "[$now] DISABLE_NOTIFICATIONS;$now" > /data/nagios//var/rw/nagios.cmd

