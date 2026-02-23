bind:
  pkg:
    - installed

/etc/named.conf:
  file.managed:
    - source: salt://bind/files/named_forward.jinja
    - user: root
    - group: root
    - mode: 0644
    - template: jinja
