bind:
  pkg.installed:
    - pkgs:
      - bind
      - bind-utils

/etc/named.conf:
  file.managed:
    - source: salt://bind-slave/files/named.conf.jinja
    - user: root
    - group: root
    - mode: 0644
    - template: jinja
