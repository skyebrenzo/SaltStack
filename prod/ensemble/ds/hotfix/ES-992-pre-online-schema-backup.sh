#!/usr/bin/env bash


sudo bash
systemctl stop unboundid-ds
sudo -u unboundid  /opt/unboundid-ds/bin/backup --backupDirectory /data/backup/unboundid-ds/pre-online-schema-backup --backendID userRoot --backupID pre-online-schema
yum -y erase symphony-directory-utils
yum -y erase unboundid-ds
rm -rf /data/unboundid-ds
yum clean all
salt-call state.highstate
sudo -u unboundid /opt/unboundid-ds/bin/stop-ds
systemctl start unboundid-ds
sleep 15
salt-call state.sls ensemble.ds.update saltenv=qa
systemctl stop unboundid-ds
# if SEVERE_WARNING: re-run with  '--ignoreCompatibilityWarnings' argument
sudo -u unboundid /opt/unboundid-ds/bin/restore --backupDirectory  /data/backup/unboundid-ds/pre-online-schema-backup
systemctl start unboundid-ds