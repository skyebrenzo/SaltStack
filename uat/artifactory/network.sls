{% from 'artifactory/files/vars.jinja' import network_src with context %}

/etc/sysconfig/network:
  file.managed:
    - source: {{ network_src }}
    - user: root
    - group: root
    - template: jinja
