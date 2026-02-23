
umask_profile_deny_world:
  file.replace:
    - name: /etc/profile
    - pattern: umask [0-9]+
    - repl: umask 0027

umask_bashrc_deny_world:
  file.replace:
    - name: /etc/bashrc
    - pattern: umask [0-9]+
    - repl: umask 0027

