qa:
  'env:qa':
    - match: grain
    - common
    - fs
    - devtools
    - monitor.client
    - monitor.client.sensu.utils.silence
    - wenger
    - infra.services.foxpass.client.config
    - ssh
    - mongodb_atlas

  'G@env:qa and G@stype:zookeeper':
    - match: compound
    - zk

  'G@env:qa and G@stype:mongo':
    - match: compound
    - mongo

  'G@env:qa and G@stype:solr':
    - match: compound
    - solr

  'G@env:qa and ( G@stype:hmaster or G@stype:hslave )':
    - match: compound
    - hadoop

  'G@env:qa and G@stype:tomcat':
    - match: compound
    - tomcat
    - symphony

  'G@env:qa and G@stype:xpod':
    - match: compound
    - xpod

  'G@env:qa and G@stype:sftp':
    - match: compound
    - sftp

  'G@env:qa and G@stype:monitor-server':
    - match: compound
    - monitor-server

  'G@env:qa and G@stype:elasticsearch':
    - match: compound
    - elk.sysctl
    - elk.elasticsearch

  'G@env:qa and G@stype:logstash':
    - match: compound
    - elk.logstash

  'G@env:qa and G@stype:nginx':
    - match: compound
    - nginx

  'G@env:qa and G@stype:mysql':
    - match: compound
    - mysql

  'G@env:qa and G@stype:powerdns':
    - match: compound
    - powerdns

