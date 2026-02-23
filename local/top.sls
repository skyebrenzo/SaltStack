local:
  'env:local':
    - match: grain
    - common
    - fs
    - localtools
    - monitoring
    - wenger

  'G@env:local and G@stype:zookeeper':
    - match: compound
    - zk

  'G@env:local and G@stype:mongo':
    - match: compound
    - mongo

  'G@env:local and G@stype:solr':
    - match: compound
    - solr

  'G@env:local and G@stype:kafka':
    - match: compound
    - kafka

  'G@env:local and G@stype:kafka-manager':
    - match: compound
    - kafka.manager

  'G@env:local and ( G@stype:hmaster or G@stype:hslave )':
    - match: compound
    - hadoop

  'G@env:local and G@stype:tomcat':
    - match: compound
    - tomcat
    - symphony

  'G@env:local and G@stype:xpod':
    - match: compound
    - xpod

  'G@env:local and G@stype:sftp':
    - match: compound
    - sftp

  'G@env:local and G@stype:nameserver':
    - match: compound
    - dns.nameserver

  'G@env:local and G@stype:monitor-server':
    - match: compound
    - monitor-server

  'G@env:local and ( G@stype:elasticsearch or G@stype:logstash or G@stype:kibana or G@stype:nginx )':
    - match: compound
    - elk

  'G@env:local and G@stype:ensemble':
    - match: compound
    - ensemble.common

  'G@env:local and G@stype:ensds':
    - match: compound
    - ensemble.ds

  'G@env:local and G@stype:ensrapi':
    - match: compound
    - ensemble.rapi

  '*jenkins-mj*':
    - jenkins
