
common_finish_first_boot:
  file.replace:
    - name: /etc/salt/grains
    - pattern: __FIRST_BOOT__
    - repl: completed

common_finish_first_state:
  file.replace:
    - name: /etc/salt/grains
    - pattern: __FIRST_STATE__
    - repl: completed

