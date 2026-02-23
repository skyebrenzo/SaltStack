{% from 'infra/security/assets/inc.sls' import security_apps_dir %}
{% from 'hadoop/inc.sls' import hadoop_user,hadoop_group %}

hadoop_install_certs:
  file.managed:
    - name: /data/hadoop/certs/keystore
    - source: salt://_a_binaries/certs/{{ security_apps_dir }}/tomcat/symphony_self_signed_wildcard.jks
    - user: {{ hadoop_user }}
    - group: {{ hadoop_group }}
    - dir_mode: 750
    - mode: 640

hadoop_install_truststore:
  file.managed:
    - name: /data/hadoop/certs/symphony_truststore
    - source: salt://_a_binaries/certs/{{ security_apps_dir }}/tomcat/tomcat.truststore
    - user: {{ hadoop_user }}
    - group: {{ hadoop_group }}
    - dir_mode: 750
    - mode: 640
