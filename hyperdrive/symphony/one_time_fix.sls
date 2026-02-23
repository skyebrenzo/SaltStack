#this is here to fix special cases for local_vm -- some can be externalized and made in a generic way
fix_download_hazelcast_jar:
  cmd.run:
    - name: wget https://services:Services123456@repo.symphony.com/artifactory/maven-repo1-cache/com/hazelcast/hazelcast-all/3.5.4/hazelcast-all-3.5.4.jar
    - cwd: /opt/tomcat/extensions/

fix_remove_enterprise_hazelcast_jar:
  cmd.run:
    - name: rm -f hazelcast-enterprise*.jar
    - cwd: /opt/tomcat/extensions/
