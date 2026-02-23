start_zookeeper:
  service.running:
    - name: zookeeper

start_hadoop:
  service.running:
    - name: hadoop

start_hbase:
  service.running:
    - name: hbase

start_mongod:
  service.running:
    - name: mongod

start_elasticsearch:
  service.running:
    - name: elasticsearch

start_solr:
  service.running:
    - name: solr