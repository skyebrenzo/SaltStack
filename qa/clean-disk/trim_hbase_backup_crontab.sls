trim_hbase_crontab:
  file.blockreplace:
    - name: /etc/crontab
    - marker_start: "# START managed zone: hbase backup trim -DO-NOT-EDIT-"
    - marker_end: "# END managed zone: hbase backup trim--"
    - content: |
        15 1 * * * root "rm -rf /data/backups/hbase.last > /dev/null"
    - append_if_not_found: True
    - backup: '.bak'
    - show_changes: True
