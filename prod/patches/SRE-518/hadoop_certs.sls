{% from 'common/env_vars.sls' import client_short,env,stype,os,hostname,domain,allinone,allinone_ha,
                                     pod_name,pod_defaults,pod_config,zk_quorum,public_pod,cloud_provider,
                                     java %}
{% from 'hadoop/inc.sls' import hadoop_user,hadoop_group,hbase_user,hbase_group,
                                hadoop_install_dir,hbase_install_dir,
                                hadoop_data_dir,hbase_data_dir,
                                hadoop_home_dir,hbase_home_dir,
                                ha_namenode,ha_nn1,ha_nn2,qjm_nodes %}

{% from 'infra/security/assets/inc.sls'                 import security_apps_dir %}
{% from 'infra/security/assets/services/tomcat/inc.sls' import truststore_pw, keystore_pw %}


{% if (stype == 'hslave' or 'hslave' in stype) or (stype == 'hmaster' or 'hmaster' in stype) %}

hadoop_ssl_server:
  file.managed:
    - name: {{ hadoop_data_dir }}/config/ssl-server.xml
    - source: salt://hadoop/files/ssl-server.jinja
    - user: {{ hadoop_user }}
    - group: {{ hadoop_group }}
    - template: jinja
    - defaults:
        truststore_pw: {{ truststore_pw }}
        keystore_pw: {{ keystore_pw }}

hadoop_ssl_client:
  file.managed:
    - name: {{ hadoop_data_dir }}/config/ssl-client.xml
    - source: salt://hadoop/files/ssl-client.jinja
    - user: {{ hadoop_user }}
    - group: {{ hadoop_group }}
    - template: jinja
    - defaults:
        truststore_pw: {{ truststore_pw }}
        keystore_pw: {{ keystore_pw }}

hadoop_install_certs:
  file.managed:
    - name: /data/hadoop/certs/keystore
    - source: salt://_a_binaries/certs/{{ security_apps_dir }}/tomcat/symphony_self_signed_wildcard.jks
    - user: {{ hadoop_user }}
    - group: {{ hadoop_group }}
    - dir_mode: 750
    - file_mode: 640

hadoop_install_truststore:
  file.managed:
    - name: /data/hadoop/certs/symphony_truststore
    - source: salt://_a_binaries/certs/{{ security_apps_dir }}/tomcat/tomcat.truststore
    - user: {{ hadoop_user }}
    - group: {{ hadoop_group }}
    - dir_mode: 750
    - file_mode: 640

{% endif %}
