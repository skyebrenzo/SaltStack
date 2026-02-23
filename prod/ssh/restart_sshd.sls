sshd_restart:
  cmd.run:
    - name: systemctl restart sshd
    - runas: root
