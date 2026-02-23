run_plugins_removal:
  cmd.script:
    - name: plugins_cleanup
    - source: salt://elk/files/plugins_removal.sh
    - cwd: /
