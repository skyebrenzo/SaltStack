
hosts_mine_test:
  file.managed:
    - name: /etc/hosts_mine.txt
    - source: salt://common/files/hosts_mine.jinja
    - template: jinja

