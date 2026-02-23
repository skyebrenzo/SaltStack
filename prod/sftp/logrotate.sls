
sftp_logrotate_conf:
  file.managed:
    - name: /etc/logrotate.d/sftp
    - mode: 0644
    - contents: |
        /data/sftp/log/sftp.log {
           rotate 14
           size 200k
           delaycompress
           create 0644 root root
           postrotate
              systemctl restart rsyslog > /dev/null
           endscript
        }

