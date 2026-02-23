hdfs_fsck:
  cmd.run:
    - name: (( $(/opt/hadoop/bin/hdfs fsck / 2>&1 | grep HEALTHY | wc -l) == 2 ))
    - runas: hadoop