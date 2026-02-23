#!/usr/bin/env python

import subprocess
import string

hbase_replication_peer_hdfs_name_node = '{{ hbase_replication_peer_hdfs_name_node}}'
snapshot_suffix = '{{ snapshot_suffix }}'
hbase = '{{ hbase_install_dir }}/bin/hbase'
SnapshotInfo = "org.apache.hadoop.hbase.snapshot.SnapshotInfo"
ExportSnapshot = "org.apache.hadoop.hbase.snapshot.ExportSnapshot"

def get_snapshots_dict(remote_dir=None):
    if remote_dir is None:
        snapshots_list = subprocess.check_output([hbase, SnapshotInfo, "-list-snapshots"])
    else:
        snapshots_list = subprocess.check_output([hbase, SnapshotInfo, "-list-snapshots", "-remote-dir", remote_dir])
    snapshots_dict = {}
    for s in snapshots_list.splitlines():
        if snapshot_suffix in s:
            s = s.translate(None, string.whitespace)
            (name, date, table) = s.split('|')
            snapshots_dict[name] = {'date': date, 'table': table, 'raw': s}
    return snapshots_dict

snapshots_source_dict = get_snapshots_dict()
snapshots_remote_dict = get_snapshots_dict(remote_dir=hbase_replication_peer_hdfs_name_node)

for name in snapshots_source_dict:
    if name in snapshots_remote_dict and snapshots_source_dict[name]['raw'] == snapshots_remote_dict[name]['raw']:
        continue
    else:
        print "{} {} -snapshot {} -copy-to {} -overwrite".format(hbase,ExportSnapshot,name,hbase_replication_peer_hdfs_name_node)
