{% set data = salt['pillar.get']('data', {}) %}

check_zk_sync:
  cmd.script:
    - name: "salt://zk/files/sync_check.sh"
    - onlyif: |
        [ "leader" = $(echo srvr | nc localhost 2181 | grep Mode | cut -d: -f 2|xargs) ]


