{% from 'common/env_vars.sls' import env,hostname,pod_config,grafana_token -%}
{% from 'monitor/client/telegraf/templates/inc.sls' import grafana_host, grafana_username, grafana_password, grafana_protocol -%}

{% if env == 'dev' or env == 'qa' %}
{% set header = '-H "Accept: application/json" -H "Content-Type: application/json" -H "Authorization:Bearer ' + grafana_token + '"' -%}
{% else %}
{% set header = '-H "Accept: application/json" -H "Content-Type: application/json" -H "Authorization:Basic ' + grafana_token + '"' -%}
{% endif %}

{% set grafana_url = "%s://%s/api/dashboards/import" % (grafana_protocol, grafana_host)-%}
{% set grafana_url2 = "%s://%s/api/dashboards/db" % (grafana_protocol, grafana_host)-%}
{% set grafana_datasource_url = "%s://%s/api/datasources" % (grafana_protocol, grafana_host)-%}

{# Add Datasources to grafana #}
/etc/telegraf/telegraf.d/datasources/telegraf.json:
  file.managed:
    - source: salt://monitor/server/grafana/charts/datasources/telegraf.jinja
    - makedirs: True
    - user: root
    - group: root
    - dir_mode: 0644
    - file_mode: 0644
    - template: jinja
  cmd.run:
    - name: 'curl {{ header }} -X POST --data @/etc/telegraf/telegraf.d/datasources/telegraf.json {{ grafana_datasource_url }}'

/etc/telegraf/telegraf.d/datasources/fluentd.json:
  file.managed:
    - source: salt://monitor/server/grafana/charts/datasources/fluentd.jinja
    - makedirs: True
    - user: root
    - group: root
    - dir_mode: 0644
    - file_mode: 0644
    - template: jinja
  cmd.run:
    - name: 'curl {{ header }} -X POST --data @/etc/telegraf/telegraf.d/datasources/fluentd.json {{ grafana_datasource_url }}'

{# Add charts to grafana #}
/etc/telegraf/telegraf.d/charts/grafana-hbase-template.json:
  file.managed:
    - source: salt://monitor/server/grafana/charts/dashboard/hbase_dashboard.jinja
    - makedirs: True
    - user: root
    - group: root
    - mode: 0644
    - template: jinja
  cmd.run:
    - name: 'curl {{ header }} -X POST --data @/etc/telegraf/telegraf.d/charts/grafana-hbase-template.json {{ grafana_url }}'

/etc/telegraf/telegraf.d/charts/grafana-zk-template.json:
  file.managed:
    - source: salt://monitor/server/grafana/charts/dashboard/zk_dashboard.jinja
    - makedirs: True
    - user: root
    - group: root
    - mode: 0644
    - template: jinja
  cmd.run:
    - name: 'curl {{ header }} -X POST --data @/etc/telegraf/telegraf.d/charts/grafana-zk-template.json {{ grafana_url }}'

/etc/telegraf/telegraf.d/charts/grafana-hadoop-template.json:
  file.managed:
    - source: salt://monitor/server/grafana/charts/dashboard/hadoop_dashboard.jinja
    - makedirs: True
    - user: root
    - group: root
    - mode: 0644
    - template: jinja
  cmd.run:
    - name: 'curl {{ header }} -X POST --data @/etc/telegraf/telegraf.d/charts/grafana-hadoop-template.json {{ grafana_url }}'

/etc/telegraf/telegraf.d/charts/grafana-solr-template.json:
  file.managed:
    - source: salt://monitor/server/grafana/charts/dashboard/solr_dashboard.jinja
    - makedirs: True
    - user: root
    - group: root
    - mode: 0644
    - template: jinja
  cmd.run:
    - name: 'curl {{ header }} -X POST --data @/etc/telegraf/telegraf.d/charts/grafana-solr-template.json {{ grafana_url }}'

/etc/telegraf/telegraf.d/charts/grafana-tomcat-template.json:
  file.managed:
    - source: salt://monitor/server/grafana/charts/dashboard/tomcat_dashboard.jinja
    - makedirs: True
    - user: root
    - group: root
    - mode: 0644
    - template: jinja
  cmd.run:
    - name: 'curl {{ header }} -X POST --data @/etc/telegraf/telegraf.d/charts/grafana-tomcat-template.json {{ grafana_url }}'

/etc/telegraf/telegraf.d/charts/grafana-xpod-template.json:
  file.managed:
    - source: salt://monitor/server/grafana/charts/dashboard/xpod_dashboard.jinja
    - makedirs: True
    - user: root
    - group: root
    - mode: 0644
    - template: jinja
  cmd.run:
    - name: 'curl {{ header }} -X POST --data @/etc/telegraf/telegraf.d/charts/grafana-xpod-template.json {{ grafana_url }}'

/etc/telegraf/telegraf.d/charts/grafana-mongodb-template.json:
  file.managed:
    - source: salt://monitor/server/grafana/charts/dashboard/mongodb_dashboard.jinja
    - makedirs: True
    - user: root
    - group: root
    - mode: 0644
    - template: jinja
  cmd.run:
    - name: 'curl {{ header }} -X POST --data @/etc/telegraf/telegraf.d/charts/grafana-mongodb-template.json {{ grafana_url }}'

/etc/telegraf/telegraf.d/charts/grafana-nginx-template.json:
  file.managed:
    - source: salt://monitor/server/grafana/charts/dashboard/nginx_dashboard.jinja
    - makedirs: True
    - user: root
    - group: root
    - mode: 0644
    - template: jinja
  cmd.run:
    - name: 'curl {{ header }} -X POST --data @/etc/telegraf/telegraf.d/charts/grafana-nginx-template.json {{ grafana_url }}'

/etc/telegraf/telegraf.d/charts/grafana-elasticsearch-template.json:
  file.managed:
    - source: salt://monitor/server/grafana/charts/dashboard/elasticsearch_dashboard.jinja
    - makedirs: True
    - user: root
    - group: root
    - mode: 0644
    - template: jinja
  cmd.run:
    - name: 'curl {{ header }} -X POST --data @/etc/telegraf/telegraf.d/charts/grafana-elasticsearch-template.json {{ grafana_url }}'

/etc/telegraf/telegraf.d/charts/grafana-podmetrics-template.json:
  file.managed:
    - source: salt://monitor/server/grafana/charts/dashboard/pod_dashboard.jinja
    - makedirs: True
    - user: root
    - group: root
    - mode: 0644
    - template: jinja
  cmd.run:
    - name: 'curl {{ header }} -X POST --data @/etc/telegraf/telegraf.d/charts/grafana-podmetrics-template.json {{ grafana_url }}'

/etc/telegraf/telegraf.d/charts/grafana-rapi-template.json:
  file.managed:
    - source: salt://monitor/server/grafana/charts/dashboard/rapi_dashboard.jinja
    - makedirs: True
    - user: root
    - group: root
    - mode: 0644
    - template: jinja
  cmd.run:
    - name: 'curl {{ header }} -X POST --data @/etc/telegraf/telegraf.d/charts/grafana-rapi-template.json {{ grafana_url }}'

/etc/telegraf/telegraf.d/charts/grafana-hystrix-template.json:
    file.managed:
      - source: salt://monitor/server/grafana/charts/dashboard/hystrix_dashboard.jinja
      - makedirs: True
      - user: root
      - group: root
      - mode: 0644
      - template: jinja
    cmd.run:
      - name: 'curl {{ header }} -X POST --data @/etc/telegraf/telegraf.d/charts/grafana-hystrix-template.json {{ grafana_url }}'

/etc/telegraf/telegraf.d/charts/grafana-unboundid-template.json:
    file.managed:
      - source: salt://monitor/server/grafana/charts/dashboard/unboundid_dashboard.jinja
      - makedirs: True
      - user: root
      - group: root
      - mode: 0644
      - template: jinja
    cmd.run:
      - name: 'curl {{ header }} -X POST --data @/etc/telegraf/telegraf.d/charts/grafana-unboundid-template.json {{ grafana_url }}'

/etc/telegraf/telegraf.d/charts/grafana-kafka-template.json:
    file.managed:
      - source: salt://monitor/server/grafana/charts/dashboard/kafka_dashboard.jinja
      - makedirs: True
      - user: root
      - group: root
      - mode: 0644
      - template: jinja
    cmd.run:
      - name: 'curl {{ header }} -X POST --data @/etc/telegraf/telegraf.d/charts/grafana-kafka-template.json {{ grafana_url }}'

{# For backed up json files #}
{% set template_json = ["dlp-api","dlp-container-connect","malware-scanner","dlp-hystrix", "dlp-hazelcast","dlp-symproxy","hazelcast","host", "content-export"] -%}
{% for json in template_json %}
delete_json_{{ json }}:
  file.absent:
    - name: /etc/telegraf/telegraf.d/charts/grafana-{{ json }}-template.json

/etc/telegraf/telegraf.d/charts/grafana-{{ json }}-template.json:
  file.managed:
    - source: salt://monitor/server/grafana/charts/templates/template-json/grafana-{{ json }}-template.jinja
    - user: root
    - group: root
    - dir_mode: 0644
    - file_mode: 0644
    - template: jinja
  cmd.run:
     - names:
       - 'curl {{ header }} -X DELETE {{ grafana_url2 }}/{{ json }}-metrics'
       - 'curl {{ header }} -X POST --data @/etc/telegraf/telegraf.d/charts/grafana-{{json}}-template.json {{ grafana_url2 }}'
{% endfor %}

/etc/telegraf/telegraf.d/charts/grafana-rtc-cs-template.json:
    file.managed:
      - source: salt://monitor/server/grafana/charts/dashboard/rtc_cs_dashboard.jinja
      - makedirs: True
      - user: root
      - group: root
      - mode: 0644
      - template: jinja
    cmd.run:
      - name: 'curl {{ header }} -X POST --data @/etc/telegraf/telegraf.d/charts/grafana-rtc-cs-template.json {{ grafana_url2 }}'

/etc/telegraf/telegraf.d/charts/grafana-rtc-cs-drilldown-template.json:
    file.managed:
      - source: salt://monitor/server/grafana/charts/dashboard/rtc_cs_drilldown_dashboard.jinja
      - makedirs: True
      - user: root
      - group: root
      - mode: 0644
      - template: jinja
    cmd.run:
      - name: 'curl {{ header }} -X POST --data @/etc/telegraf/telegraf.d/charts/grafana-rtc-cs-drilldown-template.json {{ grafana_url2 }}'


/etc/telegraf/telegraf.d/charts/grafana-rtc-mbr-template.json:
    file.managed:
      - source: salt://monitor/server/grafana/charts/dashboard/rtc_mbr_dashboard.jinja
      - makedirs: True
      - user: root
      - group: root
      - mode: 0644
      - template: jinja
    cmd.run:
      - name: 'curl {{ header }} -X POST --data @/etc/telegraf/telegraf.d/charts/grafana-rtc-mbr-template.json {{ grafana_url2 }}'

/etc/telegraf/telegraf.d/charts/grafana-rtc-sb-template.json:
    file.managed:
      - source: salt://monitor/server/grafana/charts/dashboard/rtc_sb_dashboard.jinja
      - makedirs: True
      - user: root
      - group: root
      - mode: 0644
      - template: jinja
    cmd.run:
      - name: 'curl {{ header }} -X POST --data @/etc/telegraf/telegraf.d/charts/grafana-rtc-sb-template.json {{ grafana_url2 }}'
