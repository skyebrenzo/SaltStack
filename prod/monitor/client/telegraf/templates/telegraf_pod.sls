
/etc/telegraf/telegraf.d/kafka.conf:
  file.managed:
    - source: salt://monitor/client/telegraf/templates/kafka.jinja
    - makedirs: True
    - user: telegraf
    - group: telegraf
    - mode: 0644
    - template: jinja

/etc/telegraf/telegraf.d/zookeeper.conf:
  file.managed:
    - source: salt://monitor/client/telegraf/templates/zookeeper.jinja
    - makedirs: True
    - user: telegraf
    - group: telegraf
    - mode: 0644
    - template: jinja

#Add metrics collection for solr
/etc/telegraf/telegraf.d/solr.conf:
  file.managed:
    - source: salt://monitor/client/telegraf/templates/solr.jinja
    - makedirs: True
    - user: telegraf
    - group: telegraf
    - mode: 0644
    - template: jinja

/etc/telegraf/telegraf.d/tomcat.conf:
  file.managed:
    - source: salt://monitor/client/telegraf/templates/tomcat.jinja
    - makedirs: True
    - user: telegraf
    - group: telegraf
    - mode: 0644
    - template: jinja

#Add metrics collection for xpod
/etc/telegraf/telegraf.d/xpod.conf:
  file.managed:
    - source: salt://monitor/client/telegraf/templates/xpod.jinja
    - makedirs: True
    - user: telegraf
    - group: telegraf
    - mode: 0644
    - template: jinja

#Add metrics collection for hadoop
/etc/telegraf/telegraf.d/hadoop.conf:
  file.managed:
    - source: salt://monitor/client/telegraf/templates/hadoop.jinja
    - makedirs: True
    - user: telegraf
    - group: telegraf
    - mode: 0644
    - template: jinja

#Add metrics collection for hbase master
/etc/telegraf/telegraf.d/hbase_master.conf:
  file.managed:
    - source: salt://monitor/client/telegraf/templates/hbase_master.jinja
    - makedirs: True
    - user: telegraf
    - group: telegraf
    - mode: 0644
    - template: jinja

#Add metrics collection for hbase region server
/etc/telegraf/telegraf.d/hbase_regionserver.conf:
  file.managed:
    - source: salt://monitor/client/telegraf/templates/hbase_regionserver.jinja
    - makedirs: True
    - user: telegraf
    - group: telegraf
    - mode: 0644
    - template: jinja

#Add metrics collection for mongo_db
/etc/telegraf/telegraf.d/mongo_db.conf:
  file.managed:
    - source: salt://monitor/client/telegraf/templates/mongo_db.jinja
    - makedirs: True
    - user: telegraf
    - group: telegraf
    - mode: 0644
    - template: jinja

#Add metrics collection for nginx
/etc/telegraf/telegraf.d/nginx.conf:
  file.managed:
    - source: salt://monitor/client/telegraf/templates/nginx.jinja
    - makedirs: True
    - user: telegraf
    - group: telegraf
    - mode: 0644
    - template: jinja

#Add metrics collection for elasticsearch
/etc/telegraf/telegraf.d/elasticsearch.conf:
  file.managed:
    - source: salt://monitor/client/telegraf/templates/elasticsearch.jinja
    - makedirs: True
    - user: telegraf
    - group: telegraf
    - mode: 0644
    - template: jinja

#Add metrics collection for hazelcast
/etc/telegraf/telegraf.d/hazelcast.conf:
  file.managed:
    - source: salt://monitor/client/telegraf/templates/hazelcast.jinja
    - makedirs: True
    - user: telegraf
    - group: telegraf
    - mode: 0644
    - template: jinja


telegraf_watch_files:
  service.running:
    - name: telegraf
    - enable: False
    - full_restart: True
    - watch:
      - file: /etc/telegraf/telegraf.conf
