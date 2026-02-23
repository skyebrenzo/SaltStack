prod:
  'env:prod':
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

  'G@env:prod and G@stype:zookeeper':
    - match: compound
    - zk

  'G@env:prod and G@stype:mongo':
    - match: compound
    - mongo

  'G@env:prod and G@stype:solr':
    - match: compound
    - solr

  'G@env:prod and ( G@stype:hmaster or G@stype:hslave )':
    - match: compound
    - hadoop

  'G@env:prod and G@stype:tomcat':
    - match: compound
    - tomcat
    - symphony
    - scripts.configure_s3_script

  'G@env:prod and G@stype:xpod':
    - match: compound
    - xpod

  'G@env:prod and G@stype:sftp':
    - match: compound
    - sftp

  'G@env:prod and G@stype:monitor-server':
    - match: compound
    - monitor-server

  'G@env:prod and G@stype:elasticsearch':
    - match: compound
    - elk.sysctl
    - elk.elasticsearch

  'G@env:prod and G@stype:logstash':
    - match: compound
    - elk.logstash
    - splunk.universal-forwarder
    - scripts.mv_gzlogs_to_s3

  'G@env:prod and G@stype:nginx':
    - match: compound
    - nginx

  'G@env:prod and G@stype:mysql':
    - match: compound
    - mysql

  'G@env:prod and G@stype:powerdns':
    - match: compound
    - powerdns
