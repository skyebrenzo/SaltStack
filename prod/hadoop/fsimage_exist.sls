# Check if the file count of /data/dfs/nn/current/fsimage_*.md5 under one day range is not 0
fsimage_exist:
  cmd.run:
    - name: [ $(find /data/dfs/nn/current/ -type f -iname fsimage_*.md5 -mtime -1 | wc -l) -ne 0 ]
    - runas: root