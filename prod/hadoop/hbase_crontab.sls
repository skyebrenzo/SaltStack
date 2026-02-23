{% from 'common/env_vars.sls' import env,stype %}

{% set hbase_boot = salt['grains.get']('hbase_boot', False) %}

{% if stype == 'hmaster' or 'hmaster' in stype %}
{% if hbase_boot == True %}

{% if env == 'prod' %}
hbase_crontab_prod:
  file.blockreplace:
    - name: /etc/crontab
    - marker_start: "# START managed zone: hbase backup -DO-NOT-EDIT-"
    - marker_end: "# END managed zone: hbase backup --"
    - content: |
        #
        # NOTE: HBase snapshots and export of snapshots have been turned off (see ES-6870) as of 2017-04-06
        #       high I/O load can lead to POD instability - please contact #ES_TEAM before you consider re-enabling
        #
        # snapshot every hour between 7am through 12pm EST
        #15 12,13,14,15,16,17 * * * hbase source $HOME/.bashrc; /data/bin/hbase_backup.sh snapshot > /tmp/hbase_backup_snapshots.out 2>&1
        #
        # snapshot every hour between 3pm through 7pm EST
        #15 20,21,22,23,0 * * * hbase source $HOME/.bashrc; /data/bin/hbase_backup.sh snapshot > /tmp/hbase_backup_snapshots.out 2>&1
        #
        # snapshot and export to local disk twice a day: 1pm and 8pm EST
        #15 1,18 * * * hbase source $HOME/.bashrc; /data/bin/hbase_backup.sh export file /data/backups/hbase > /tmp/hbase_backup.out 2>&1
        #
    - append_if_not_found: True
    - backup: '.bak'
    - show_changes: True
{% elif env == 'hyperdrive' or env == 'deathstar' %}
hbase_crontab_vm:
  file.blockreplace:
    - name: /etc/crontab
    - marker_start: "# START managed zone: hbase backup -DO-NOT-EDIT-"
    - marker_end: "# END managed zone: hbase backup --"
    - content: |
        # we don't need to snapshot hbase for localvm
        #15 */2 * * * hbase source $HOME/.bashrc; /data/bin/hbase_backup.sh snapshot > /tmp/hbase_backup_snapshots.out 2>&1
        #45 3 * * * hbase source $HOME/.bashrc; /data/bin/hbase_backup.sh export file /data/backups/hbase > /tmp/hbase_backup.out 2>&1
    - append_if_not_found: True
    - backup: '.bak'
    - show_changes: True
{% else %}
hbase_crontab:
  file.blockreplace:
    - name: /etc/crontab
    - marker_start: "# START managed zone: hbase backup -DO-NOT-EDIT-"
    - marker_end: "# END managed zone: hbase backup --"
    - content: |
        # NOTE: HBase snapshots and export of snapshots have been turned off (see ES-6870) as of 2017-04-06
        #       high I/O load can lead to POD instability - please contact #ES_TEAM before you consider re-enabling
        #
        # snapshot once a day for dev/qa/uat env at 7pm EST
        #15 0 * * * hbase source $HOME/.bashrc; /data/bin/hbase_backup.sh snapshot > /tmp/hbase_backup_snapshots.out 2>&1
        #
        # snapshot and export once a day for dev/qa/uat env at 7pm EST
        #15 0 * * * hbase source $HOME/.bashrc; /data/bin/hbase_backup.sh export file /data/backups/hbase > /tmp/hbase_backup.out 2>&1
    - append_if_not_found: True
    - backup: '.bak'
    - show_changes: True
{% endif %}

{% endif %}
{% endif %}

