
sftp_SymphonySFTPAdmin_remove:
  user.absent:
    - name: SymphonySFTPAdmin
    - purge: True

sftp_SymphonyRetentionAPP_remove:
  user.absent:
    - name: SymphonyRetentionAPP
    - purge: True

sftp_sftpadmin_remove:
  group.absent:
    - name: sftpadmin

sftp_sftponly_remove:
  group.absent:
    - name: sftponly

