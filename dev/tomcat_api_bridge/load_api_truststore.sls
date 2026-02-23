api_bridge_install_keystore:
  file.managed:
    - name: /data/tomcat/certs/truststore
    - source: salt://_a_binaries/certs/tomcat/apibridge/truststore
    - user: tomcat
    - group: tomcat
    - mode: 640
    - replace: false
    
