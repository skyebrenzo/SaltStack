{% from 'common/env_vars.sls' import old_pod,hostname,domain %}

{% set zk_host = old_pod + '-zookeeper1' + '.' + domain + '/solr' %}
{% set zk_cli = '/data/solr-4.10.2/example/scripts/cloud-scripts/zkcli.sh' %}

ES-434_socialmessage_config:
  file.managed:
    - name: /data/solr/collections/socialmessage/conf/solrconfig.xml
    - source: salt://patches/ES-434/solrconfig.xml
    - backup: True
    - user: centos
    - group: centos
    - mode: 644

ES-434_room_config:
  file.managed:
    - name: /data/solr/collections/room/conf/solrconfig.xml
    - source: salt://patches/ES-434/solrconfig.xml
    - backup: True
    - user: centos
    - group: centos
    - mode: 644

ES-434_directory_config:
  file.managed:
    - name: /data/solr/collections/directory/conf/solrconfig.xml
    - source: salt://patches/ES-434/solrconfig.xml
    - backup: True
    - user: centos
    - group: centos
    - mode: 644

ES-434_socialmessage_schema:
  file.managed:
    - name: /data/solr/collections/socialmessage/conf/schema.xml
    - source: salt://patches/ES-434/schema_socialmessage.xml
    - backup: True
    - user: centos
    - group: centos
    - mode: 644

