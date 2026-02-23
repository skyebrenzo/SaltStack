uat:
  'env:uat':
    - match: grain
    - common
    - fs
    - devtools
    - monitor.client
    - monitor.client.sensu.utils.silence
    - monitor.datadog.downtime_minion_1h
    - security
    - wenger
    - infra.services.foxpass.client.config
    - inspector.install
    - ssh
    - mongodb_atlas

  'G@env:uat and G@stype:zookeeper':
    - match: compound
    - zk

  'G@env:uat and G@stype:mongo':
    - match: compound
    - mongo

  'G@env:uat and G@stype:solr':
    - match: compound
    - solr

  'G@env:uat and ( G@stype:hmaster or G@stype:hslave )':
    - match: compound
    - hadoop

  'G@env:uat and G@stype:tomcat':
    - match: compound
    - tomcat
    - symphony

  'G@env:uat and G@stype:xpod':
    - match: compound
    - xpod

  'G@env:uat and G@stype:sftp':
    - match: compound
    - sftp

  'G@env:uat and G@stype:monitor-server':
    - match: compound
    - monitor-server

  'G@env:uat and G@stype:elasticsearch':
    - match: compound
    - elk.sysctl
    - elk.elasticsearch

  'G@env:uat and G@stype:logstash':
    - match: compound
    - elk.logstash
    - splunk.universal-forwarder
    - scripts.mv_gzlogs_to_s3

  'G@env:uat and G@stype:nginx':
    - match: compound
    - nginx

  'G@env:uat and G@stype:mysql':
    - match: compound
    - mysql

  'G@env:uat and G@stype:powerdns':
    - match: compound
    - powerdns

