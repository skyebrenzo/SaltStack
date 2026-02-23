

push_jars_metadata_md5_pre:
  cmd.run:
    - name: md5sum /opt/tomcat/extensions/metadata-0.6.1.jar

push_jars_metadata:
  file.managed:
    - name: /opt/tomcat/extensions/metadata-0.6.1.jar
    - source: salt://_a_binaries/x/metadata-0.6.1.jar
    - user: tomcat
    - group: tomcat
    - mode: 755

push_jars_metadata_md5_post:
  cmd.run:
    - name: md5sum /opt/tomcat/extensions/metadata-0.6.1.jar

{####################################}

push_jars_index_md5_pre:
  cmd.run:
    - name: md5sum /opt/tomcat/webapps/index.war

push_jars_index_md5_rm:
  cmd.run:
    - name: rm -f /opt/tomcat/extensions/index.war

push_jars_index:
  file.managed:
    - name: /opt/tomcat/webapps/index.war
    - source: salt://_a_binaries/x/index.war
    - user: tomcat
    - group: tomcat
    - mode: 755

push_jars_index_md5_post:
  cmd.run:
    - name: md5sum /opt/tomcat/webapps/index.war

{####################################}

push_jars_data_md5_pre:
  cmd.run:
    - name: md5sum /opt/tomcat/extensions/data-0.6.1.jar

push_jars_data:
  file.managed:
    - name: /opt/tomcat/extensions/data-0.6.1.jar
    - source: salt://_a_binaries/x/data-0.6.1.jar
    - user: tomcat
    - group: tomcat
    - mode: 755

push_jars_data_md5_post:
  cmd.run:
    - name: md5sum /opt/tomcat/extensions/data-0.6.1.jar

{####################################}

push_jars_pubnub_md5_pre:
  cmd.run:
    - name: md5sum /opt/tomcat/webapps/pubnub.war

push_jars_pubnub_md5_rm:
  cmd.run:
    - name: rm -f /opt/tomcat/extensions/pubnub.war

push_jars_pubnub:
  file.managed:
    - name: /opt/tomcat/webapps/pubnub.war
    - source: salt://_a_binaries/x/pubnub.war
    - user: tomcat
    - group: tomcat
    - mode: 755

push_jars_pubnub_md5_post:
  cmd.run:
    - name: md5sum /opt/tomcat/webapps/pubnub.war

