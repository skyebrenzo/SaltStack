{% from 'artifactory/files/vars.jinja' import hostsrc with context %}

/etc/hostname:
  file.managed:
    - name: /etc/hostname
    - source: {{ hostsrc }}
    - template: jinja
    - user: root
    - group: root
