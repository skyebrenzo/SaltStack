{% from 'common/env_vars.sls' import env,hostname %}

{% set user = pillar['elk']['master']['elasticsearch']['user'] %}
{% set group = pillar['elk']['master']['elasticsearch']['group'] %}

elk_elasticsearch_shutdown_node_sh:
  file.managed:
    - name: /opt/elasticsearch/bin/shutdown_node.sh
    - source: salt://elk/es/files/shutdown_node.jinja
    - user: {{ user }}
    - group: {{ group }}
    - mode: 750
    - template: jinja

elk_elasticsearch_shutdown_node:
  cmd.run:
    - name: /opt/elasticsearch/bin/shutdown_node.sh {{ hostname }}

