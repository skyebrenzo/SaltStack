{% set stype = salt['grains.get']('stype') %}
{% if 'kibana' in stype and 'elasticsearch' in stype %}

elasticsearch_is_up:
  service.running:
    - name: elasticsearch

kibana_is_up:
  service.running:
    - name: kibana 

kibana_index_config:
  file.managed:
    - name: /data/kibana/bin/kibana_configure_index_pattern.sh
    - source: salt://elk/kibana/files/kibana_configure_index_pattern.jinja
    - mode: 640
    - template: jinja
    - watch:
      - elasticsearch_is_up 

create_index_pattern:
  cmd.run:
    - name: sh /data/kibana/bin/kibana_configure_index_pattern.sh 2> /dev/null
    - watch:
      - kibana_index_config 

{% endif %}



