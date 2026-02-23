#this is here to fix special cases for local_vm -- some can be externalized and made in a generic way
fix_aws_region:
  file.replace:
    - name: /data/tomcat/config/environment.sh
    - pattern: enable.allowed.domains=true
    - repl: 'enable.allowed.domains=true \\\n-Daws.region=us-west-2 \\\n-Dcom.symphony.hazelcast.serverConfigFileName=hazelcast-local.xml \\\n-Dcom.symphony.hazelcast.clientEnabled=false'

fix_tomcat_start:
  file.replace:
    - name: /data/tomcat/config/catalina.properties
    - pattern: tomcat.util.scan.StandardJarScanFilter.jarsToSkip=
    - repl: 'tomcat.util.scan.StandardJarScanFilter.jarsToSkip=*.jar,'
