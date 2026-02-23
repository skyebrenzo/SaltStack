{% from 'artifactory/files/vars.jinja' import hostssrc with context %}

/etc/hosts:
  file.managed:
    - source: {{ hostssrc }}
    - user: root
    - group: root
    - template: jinja
