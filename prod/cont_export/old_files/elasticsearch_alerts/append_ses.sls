append_ses:
  cmd.script:
    - source: salt://watcher/files/add_ses.sh
    - user: root
    - group: root
    - shell: /bin/bash
