test:
  'env:test':
    - match: grain
    - symphony_os.check
    - common
    - fs
    - devtools
    - monitoring
    - wenger

  'G@env:test and G@stype:zookeeper':
    - match: compound
    - zk

  'G@env:test and G@stype:mongo':
    - match: compound
    - mongo

  'G@env:test and G@stype:solr':
    - match: compound
    - solr

  'G@env:test and G@stype:kafka':
    - match: compound
    - kafka

  'G@env:test and G@stype:kafka-manager':
    - match: compound
    - kafka.manager

  'G@env:test and ( G@stype:hmaster or G@stype:hslave )':
    - match: compound
    - hadoop

  'G@env:test and G@stype:tomcat':
    - match: compound
    - tomcat
    - symphony

  'G@env:test and G@stype:xpod':
    - match: compound
    - xpod

  'G@env:test and G@stype:sftp':
    - match: compound
    - sftp

  'G@env:test and G@stype:nameserver':
    - match: compound
    - dns.nameserver

  'G@env:test and G@stype:monitor-server':
    - match: compound
    - monitor-server

  'G@env:test and G@stype:elasticsearch':
    - match: compound
    - elk.sysctl
    - elk.elasticsearch

  'G@env:test and G@stype:logstash':
    - match: compound
    - elk.logstash

  'G@env:test and G@stype:kibana':
    - match: compound
    - elk.kibana

  'G@env:test and ( G@stype:nginx )':
    - match: compound
    - nginx

  'G@env:test and G@stype:ensemble':
    - match: compound
    - ensemble.common

  'G@env:test and G@stype:ensds':
    - match: compound
    - ensemble.ds

  'G@env:test and G@stype:ensrapi':
    - match: compound
    - ensemble.rapi

  '*jenkins-mj*':
    - jenkins
  '*jenkins-slave*':
    - jenkins

  'G@env:test and G@stype:jmeter':
    - match: compound
    - jmeter

  'G@env:test and G@stype:mysql':
    - match: compound
    - mysql.init
