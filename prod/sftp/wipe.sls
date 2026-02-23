
include:
  - sftp.wipe_data
  - sftp.wipe_users


sftp_wipe_gains:
  grains.list_absent:
    - name: stype
    - value: sftp

