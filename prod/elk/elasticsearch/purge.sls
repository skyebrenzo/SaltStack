elk_elasticsearch_purge:
  file.managed:
    - name: /data/bin/purge_elasticsearch.py
    - source: salt://elk/files/purge/purge_elasticsearch.py
    - user: root
    - group: root
    - mode: 0751
    - template: jinja
    - listen_in:
        - service: elasticsearch
