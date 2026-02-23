#this is here to fix special cases for local_vm -- some can be externalized and made in a generic way
add_port:
  file.replace:
    - name: /data/dcm/localhost.json
    - pattern: localhost\.symphony\.com
    - repl: 'localhost.symphony.com:8443'

fix_hazelcast:
  file.replace:
    - name: /data/dcm/localhost.json
    - pattern: hazelcast\-ec2\.xml
    - repl: 'hazelcast-local.xml'

fix_kibana:
  file.replace:
    - name: /data/kibana/src/public/index.js
    - pattern: number_of_replicas\:[ ]*1
    - repl: 'number_of_replicas: 0'

fix_tmp_relay:
  file.replace:
    - name: /data/dcm/localhost.json
    - pattern: /data/tomcat/temp
    - repl: '/tmp'

fix_es_url:
  file.replace:
    - name: /data/dcm/localhost.json
    - pattern: localhost\:9200
    - repl: 'local001.symphony.com:9200'

fix_file_permissions:
  file.directory:
      - name: /data/utils/
      - user: vagrant
      - group: vagrant
      - file_mode: 777
      - dir_mode: 777
      - makedirs: True
      - recurse:
        - user
        - group
        - mode
