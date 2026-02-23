rpm:
  'env:rpm':
    - match: grain
    - common
    - fs
    - devtools
    - monitoring

  'G@env:rpm and G@stype:zookeeper':
    - match: compound
    - zk

  'G@env:rpm and G@stype:mongo':
    - match: compound
    - mongo

  'G@env:rpm and G@stype:solr':
    - match: compound
    - solr

  'G@env:rpm and G@stype:kafka':
    - match: compound
    - kafka

  'G@env:rpm and G@stype:hmaster':
    - match: compound
    - hadoop.hmaster

  'G@env:rpm and G@stype:hslave':
    - match: compound
    - hadoop.hslave

  'G@env:rpm and G@stype:tomcat':
    - match: compound
    - tomcat

  'G@env:rpm and G@stype:tools':
    - match: compound
    - tools

  'G@env:rpm and G@stype:nameserver':
    - match: compound
    - dns.nameserver

  'G@env:rpm and G@stype:monitor-server':
    - match: compound
    - monitor-server

