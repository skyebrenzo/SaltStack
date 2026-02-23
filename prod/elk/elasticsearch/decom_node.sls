{% from 'common/env_vars.sls' import env,hostname %}

{% set user = pillar['elk']['master']['elasticsearch']['user'] %}
{% set group = pillar['elk']['master']['elasticsearch']['group'] %}

elk_elasticsearch_decom_node_sh:
  file.managed:
    - name: /opt/elasticsearch/bin/decom_node.sh
    - source: salt://elk/es/files/decom_node.jinja
    - user: {{ user }}
    - group: {{ group }}
    - mode: 750
    - template: jinja

elk_elasticsearch_decom_node:
  cmd.run:
    - name: /opt/elasticsearch/bin/decom_node.sh {{ hostname }}

