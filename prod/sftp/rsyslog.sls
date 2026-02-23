
sftp_rsyslog_conf:
  file.managed:
    - name: /etc/rsyslog.d/sftp.conf
    - mode: 0644
    - contents: |
        $AddUnixListenSocket /data/sftp/dev/log
        $FileCreateMode 0644
        LOCAL6.INFO /data/sftp/log/sftp.log

sftp_rsyslog_service:
  service.running:
    - name: rsyslog
    - enable: True
    - restart: True
    - watch:
      - file: /etc/rsyslog.d/sftp.conf
      - file: /etc/logrotate.d/sftp

