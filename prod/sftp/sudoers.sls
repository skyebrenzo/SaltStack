
sftp_sudoers_conf:
  file.managed:
    - name: /etc/sudoers.d/sftp-admin
    - contents: |
        User_Alias SFTPADMINGRP = SymphonySFTPAdmin
        Cmnd_Alias SFTPADMINCMD = /sbin/useradd, /sbin/usermod, /sbin/userdel, /bin/passwd
        SFTPADMINGRP ALL=NOPASSWD:  SFTPADMINCMD

