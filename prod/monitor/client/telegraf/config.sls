{% from 'monitor/common/inc.sls' import telegraf_enable -%}
{% if telegraf_enable %}
{% from 'common/env_vars.sls' import stype, pod_type -%}
{% if stype == 'kafka' or 'kafka' in stype -%}
/etc/telegraf/telegraf.d/kafka.conf:
  file.managed:
    - source: salt://monitor/client/telegraf/templates/kafka.jinja
    - makedirs: True
    - user: telegraf
    - group: telegraf
    - mode: 0644
    - template: jinja
{% endif %}

{% if stype == 'zookeeper' or 'zookeeper' in stype -%}
/etc/telegraf/telegraf.d/zookeeper.conf:
  file.managed:
    - source: salt://monitor/client/telegraf/templates/zookeeper.jinja
    - makedirs: True
    - user: telegraf
    - group: telegraf
    - mode: 0644
    - template: jinja
{% endif %}

{% if stype == 'solr' or 'solr' in stype -%}
#Add metrics collection for solr
/etc/telegraf/telegraf.d/solr.conf:
  file.managed:
    - source: salt://monitor/client/telegraf/templates/solr.jinja
    - makedirs: True
    - user: telegraf
    - group: telegraf
    - mode: 0644
    - template: jinja
{% endif %}

{% if stype == 'tomcat' or 'tomcat' in stype -%}
/etc/telegraf/telegraf.d/tomcat.conf:
  file.managed:
    - source: salt://monitor/client/telegraf/templates/tomcat.jinja
    - makedirs: True
    - user: telegraf
    - group: telegraf
    - mode: 0644
    - template: jinja
{% endif %}

{% if stype == 'xpod' or 'xpod' in stype -%}
#Add metrics collection for xpod
/etc/telegraf/telegraf.d/xpod.conf:
  file.managed:
    - source: salt://monitor/client/telegraf/templates/xpod.jinja
    - makedirs: True
    - user: telegraf
    - group: telegraf
    - mode: 0644
    - template: jinja
{% endif %}

{% if (stype == 'hmaster' or 'hmaster' in stype) or (stype == 'hslave' or 'hslave' in stype) -%}
#Add metrics collection for hadoop
/etc/telegraf/telegraf.d/hadoop.conf:
  file.managed:
    - source: salt://monitor/client/telegraf/templates/hadoop.jinja
    - makedirs: True
    - user: telegraf
    - group: telegraf
    - mode: 0644
    - template: jinja
{% endif %}

{% if stype == 'hmaster' or 'hmaster' in stype -%}
#Add metrics collection for hbase master
/etc/telegraf/telegraf.d/hbase_master.conf:
  file.managed:
    - source: salt://monitor/client/telegraf/templates/hbase_master.jinja
    - makedirs: True
    - user: telegraf
    - group: telegraf
    - mode: 0644
    - template: jinja
{% endif %}

{% if stype == 'hslave' or 'hslave' in stype -%}
#Add metrics collection for hbase region server
/etc/telegraf/telegraf.d/hbase_regionserver.conf:
  file.managed:
    - source: salt://monitor/client/telegraf/templates/hbase_regionserver.jinja
    - makedirs: True
    - user: telegraf
    - group: telegraf
    - mode: 0644
    - template: jinja
{% endif %}

{% if stype == 'mongo' or 'mongo' in stype -%}
#Add metrics collection for mongo_db
/etc/telegraf/telegraf.d/mongo_db.conf:
  file.managed:
    - source: salt://monitor/client/telegraf/templates/mongo_db.jinja
    - makedirs: True
    - user: telegraf
    - group: telegraf
    - mode: 0644
    - template: jinja
{% endif %}

{% if stype == 'nginx' or 'nginx' in stype -%}
#Add metrics collection for nginx
/etc/telegraf/telegraf.d/nginx.conf:
  file.managed:
    - source: salt://monitor/client/telegraf/templates/nginx.jinja
    - makedirs: True
    - user: telegraf
    - group: telegraf
    - mode: 0644
    - template: jinja
{% endif %}

{% if stype == 'elasticsearch' or 'elasticsearch' in stype -%}
#Add metrics collection for elasticsearch
/etc/telegraf/telegraf.d/elasticsearch.conf:
  file.managed:
    - source: salt://monitor/client/telegraf/templates/elasticsearch.jinja
    - makedirs: True
    - user: telegraf
    - group: telegraf
    - mode: 0644
    - template: jinja
{% endif %}

{% if stype == 'hazelcast' or 'hazelcast' in stype -%}
#Add metrics collection for hazelcast
/etc/telegraf/telegraf.d/hazelcast.conf:
  file.managed:
    - source: salt://monitor/client/telegraf/templates/hazelcast.jinja
    - makedirs: True
    - user: telegraf
    - group: telegraf
    - mode: 0644
    - template: jinja
{% endif %}

{% if stype == 'support_portal' or 'support_portal' in stype -%}
#Add metrics collection for support portal
/etc/telegraf/telegraf.d/supportportal.conf:
  file.managed:
    - source: salt://monitor/client/telegraf/templates/support_portal.jinja
    - makedirs: True
    - user: telegraf
    - group: telegraf
    - mode: 0644
    - template: jinja
{% endif %}

{% if stype == 'ensrapi' or 'ensrapi' in stype -%}
#Add metrics collection for directory rapi
/etc/telegraf/telegraf.d/rapi.conf:
  file.managed:
    - source: salt://monitor/client/telegraf/templates/rapi.jinja
    - makedirs: True
    - user: telegraf
    - group: telegraf
    - mode: 0644
    - template: jinja
{% endif %}

{% if stype == 'ensds' or 'ensds' in stype -%}
#Add metrics collection for directory unboundid
/etc/telegraf/telegraf.d/unboundid.conf:
  file.managed:
    - source: salt://monitor/client/telegraf/templates/unboundid.jinja
    - makedirs: True
    - user: telegraf
    - group: telegraf
    - mode: 0644
    - template: jinja
{% endif %}

{% if stype == 'logstash' or 'logstash' in stype -%}
#Add metrics collection for logstash pipelines
/etc/telegraf/telegraf.d/log_pipeline.conf:
  file.managed:
    - source: salt://monitor/client/telegraf/templates/logstash_pipelines.jinja
    - makedirs: True
    - user: telegraf
    - group: telegraf
    - mode: 0644
    - template: jinja
{% endif %}

{% if pod_type == 'chat' or 'chat' in pod_type -%}
#Add metrics collection for process list
/etc/telegraf/telegraf.d/proc_list.conf:
  file.managed:
    - source: salt://monitor/client/telegraf/templates/process_list.jinja
    - makedirs: True
    - user: telegraf
    - group: telegraf
    - mode: 0644
    - template: jinja
{% endif %}

{% if stype == 'tomcat' or 'tomcat' in stype -%}
/etc/telegraf/telegraf.d/dlp-api.conf:
  file.managed:
    - source: salt://monitor/client/telegraf/templates/dlp-api.jinja
    - makedirs: True
    - user: telegraf
    - group: telegraf
    - mode: 0644
    - template: jinja
{% endif %}

telegraf_watch_files:
  service.running:
    - name: telegraf
    - full_restart: True
    - watch:
      - file: /etc/telegraf/telegraf.d/*

{% endif %}
