{% from 'common/env_vars.sls' import env,user,group %}

solr_socialmessage_config:
  file.managed:
    - name: /data/solr/collections/socialmessage/conf/solrconfig.xml
    - source: salt://solr/files/solr6.socialmessage.solrconfig.xml
    - backup: True
    - user: {{ user }}
    - group: {{ group }}
    - mode: 644

solr_room_config:
  file.managed:
    - name: /data/solr/collections/room/conf/solrconfig.xml
    - source: salt://solr/files/solr6.room.solrconfig.xml
    - backup: True
    - user: {{ user }}
    - group: {{ group }}
    - mode: 644

solr_directory_config:
  file.managed:
    - name: /data/solr/collections/directory/conf/solrconfig.xml
    - source: salt://solr/files/solr6.directory.solrconfig.xml
    - backup: True
    - user: {{ user }}
    - group: {{ group }}
    - mode: 644

solr_schema_config:
  file.managed:
    - name: /data/solr/collections/directory/conf/schema.xml
    - source: salt://solr/files/solr6.directory.schema.xml
    - backup: True
    - user: {{ user }}
    - group: {{ group }}
    - mode: 644