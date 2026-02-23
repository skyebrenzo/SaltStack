{# jolokia port allocations and context assignments -#}

{% set jolokia_jar = '/data/jolokia/jolokia-jvm-1.6.0-agent.jar' -%}
{% set jolokia_ver = '1.6.0' -%}

{% set zookeeper = { "enable": True, "context": "zookeeper", "port": "7777" } -%}
{% set tomcat = { "enable": True, "context": "jolokia", "port": "8777", "process": "/opt/tomcat/bin" } -%}
{% set kafka = { "enable": True, "context": "kafka", "port": "9777" } -%}
{% set solr = { "enable": True, "context": "solr", "port": "11500" } -%}
{% set hadoop = { "enable": True, "context": "hadoop", "port": "11501" } -%}
{% set xpod_client_jolokia = { "enable": True, "context": "xpod-client", "port": "11502", "process": "/data/xpod/xpod.jar" } -%}
{% set xpod_server_jolokia = { "enable": True, "context": "xpod-server", "port": "11503" } -%}
{% set hbase_master = { "enable": True, "context": "hbasemaster", "port": "11504" } -%}
{% set hbase_region_server = { "enable": True, "context": "hbaseregionserver", "port": "11505" } -%}
{% set mongodb = { "enable": True, "process": "/opt/mongo/bin/mongod", "context": "mongod" } -%}
{% set nginx = { "enable": True, "process": "/usr/sbin/nginx", "context": "nginx" } -%}
{% set elasticsearch = { "enable": True, "process": "/opt/elasticsearch", "context": "elasticsearch-ps" } -%}
{% set hazelcast = { "enable": True, "context": "jolokia", "port": "8777", "process": "hazelcast", "jolokianame": "hazelcast" } -%}

{# added for support portal #}
{% set supportportal = { "enable": True, "context": "jolokia", "port": "11506", "process": "java" } -%}

{# added for directory api #}
{% set rapi = {"enable": True, "context": "rapi", "port": "11507", "process": "/opt/markit-directory-api/lib/"} -%}
{% set unboundid = {"enable": True, "context": "unboundid", "port": "11508", "process": "/opt/unboundid-ds/config/config.ldif"} -%}

{# for dlp-api #}
{% set dlp_api_jolokia = {"enable": True, "context": "dlp-api", "port": "11509", "process": "/opt/symphony/dlp-api"} -%}

{# added for process list #}
{% set process_list = { "enable": True, "context": "proc_list", "exe": "telegraf|.*" } -%}
