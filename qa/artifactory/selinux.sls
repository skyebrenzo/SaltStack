{% from 'artifactory/files/vars.jinja' import src with context %}

/etc/selinux/config:
  file.managed:
    - source: {{ src }}
    - user: root
    - group: root
    - template: jinja
