ce_check:
  cmd.script:
    - source: salt://watcher/files/ce_check.sh
    - user: root
    - group: root
    - shell: /bin/bash
