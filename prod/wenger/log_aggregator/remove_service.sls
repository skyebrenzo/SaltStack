remove_log-aggregator_file:
  cmd.run:
    - name: rm -rf /etc/systemd/system/log-aggregator.service

service_reload:
  cmd.run:
    - name: systemctl daemon-reload
