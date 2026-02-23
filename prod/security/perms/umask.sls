
security_perms_strict_umask:
  file.managed:
    - name: /etc/profile.d/strict_umask.sh
    - contents: umask 0007
    - user: root
    - group: root
    - mode: 644

