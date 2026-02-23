dev:
  'env:dev':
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
    - mongodb_atlas

  'G@env:dev and G@stype:zookeeper':
    - match: compound
    - zk

  'G@env:dev and G@stype:mongo':
    - match: compound
    - mongo

  'G@env:dev and G@stype:solr':
    - match: compound
    - solr

  'G@env:dev and ( G@stype:hmaster or G@stype:hslave )':
    - match: compound
    - hadoop

  'G@env:dev and G@stype:tomcat':
    - match: compound
    - tomcat
    - symphony

  'G@env:dev and G@stype:xpod':
    - match: compound
    - xpod

  'G@env:dev and G@stype:sftp':
    - match: compound
    - sftp

  'G@env:dev and G@stype:monitor-server':
    - match: compound
    - monitor-server

  'G@env:dev and G@stype:elasticsearch':
    - match: compound
    - elk.sysctl
    - elk.elasticsearch

  'G@env:dev and G@stype:logstash':
    - match: compound
    - elk.logstash

  'G@env:dev and G@stype:nginx':
    - match: compound
    - nginx

  'G@env:dev and G@stype:mysql':
    - match: compound
    - mysql

  'G@env:dev and G@stype:powerdns':
    - match: compound
    - powerdns
