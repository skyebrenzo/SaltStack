{% set pypi_url = salt['secrets.get']('pip', service='pods-common/artifactory').get('url', '') %}

pip_conf:
  file.managed:
    - name: /etc/pip.conf
    - source: salt://salt_minion/files/pip.conf.jinja
    - user: root
    - group: root
    - mode: 644
    - backup: bak
    - template: jinja
    - defaults:
        pypi_url: {{ pypi_url }}
