trim_mongo_crontab:
  file.blockreplace:
    - name: /etc/crontab
    - marker_start: "# START managed zone: mongo backup trim -DO-NOT-EDIT-"
    - marker_end: "# END managed zone: mongo backup trim--"
    - content: |
        10 2 * * * root "cd /data; find /data/backups/mongo/dump/ -name *.* -type f -mtime +7 -exec rm {} \;"
    - append_if_not_found: True
    - backup: '.bak'
    - show_changes: True
