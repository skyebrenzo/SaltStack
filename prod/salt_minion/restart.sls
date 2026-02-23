
salt_minion_restart:
  cmd.run:
    - name: |
        echo /usr/bin/salt-call --local service.restart salt-minion | at now + 2 minutes

