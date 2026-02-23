motd:
  file.managed:
    - name: /etc/profile.d/0_motd.sh
    - source: salt://ssh/files/motd.sh.jinja
    - template: jinja
    - replace: True
    - user: root
    - group: root
    - mode: 644
