stage:
  'env:stage':
    - match: grain
    - common
    - fs
    - devtools
    - monitor.client
    - monitor.client.sensu.utils.silence
    - monitor.datadog.downtime_minion_1h
    - wenger
    - infra.services.foxpass.client.config
    - ssh

  'G@env:stage and G@stype:zookeeper':
    - match: compound
    - zk

  'G@env:stage and G@stype:mongo':
    - match: compound
    - mongo

  'G@env:stage and G@stype:solr':
    - match: compound
    - solr

  'G@env:stage and ( G@stype:hmaster or G@stype:hslave )':
    - match: compound
    - hadoop

  'G@env:stage and G@stype:tomcat':
    - match: compound
    - tomcat
    - symphony

  'G@env:stage and G@stype:xpod':
    - match: compound
    - xpod

  'G@env:stage and G@stype:sftp':
    - match: compound
    - sftp

  'G@env:stage and G@stype:monitor-server':
    - match: compound
    - monitor-server

  'G@env:stage and G@stype:elasticsearch':
    - match: compound
    - elk.sysctl
    - elk.elasticsearch

  'G@env:stage and G@stype:logstash':
    - match: compound
    - elk.logstash
    - splunk.universal-forwarder
    - scripts.mv_gzlogs_to_s3

  'G@env:stage and G@stype:nginx':
    - match: compound
    - nginx

  'G@env:stage and G@stype:mysql':
    - match: compound
    - mysql

