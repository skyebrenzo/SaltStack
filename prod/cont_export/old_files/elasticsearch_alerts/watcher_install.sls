{% if not salt['file.directory_exists' ]('/opt/elasticsearch/plugins/watcher') %}
install_plugin:
  cmd.script:
    - source: salt://watcher/files/install_plugin.sh
    - user: root
    - group: root
    - shell: /bin/bash
{% endif %}
