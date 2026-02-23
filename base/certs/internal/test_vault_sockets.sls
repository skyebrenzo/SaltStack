# Usage:
# MINION=sym-cbe2-dev-chat-glb-1-ause1-all
# salt $MINION state.sls certs.internal.test_sockets saltenv=dev

{% from 'common/env_vars.sls' import pod_name,pod_config,stype_list,env %}
{% from 'hadoop/inc.sls' import ha_namenode,ha_nn1,ha_nn2 %}

{% from 'infra/security/assets/services/tomcat/inc.sls' import symphony_pki_wildcard %}

{% set host = salt['grains.get']('host', 'None') %}

{% if 'tomcat' in stype_list %}
tomcat_8443:
  certs_test.vault_socket:
    - name: 'tomcat_8443'
    - cert_name: {{ symphony_pki_wildcard }}
    - hostname: localhost
    - port: 8443
{% endif %} # stype_list

{% if 'mongo' in stype_list %}
mongo_27017:
  certs_test.vault_socket:
    - name: 'mongo_27017'
    - cert_name: {{ symphony_pki_wildcard }}
    - hostname: localhost
    - port: 27017

mongo_28017:
  certs_test.vault_socket:
    - name: 'mongo_28017'
    - cert_name: {{ symphony_pki_wildcard }}
    - hostname: localhost
    - port: 28017
{% endif %} # stype_list mongo

{% if 'solr' in stype_list %}
solr_8883:
  certs_test.vault_socket:
    - name: 'solr_8883'
    - cert_name: {{ symphony_pki_wildcard }}
    - hostname: localhost
    - port: 8883
{% endif %} # stype_list solr

{% if 'hmaster' in stype_list or (ha_namenode and (host==ha_nn1 or host==ha_nn2) ) %}
hadoop_namenode_50470:
  certs_test.vault_socket:
    - name: 'hadoop_namenode_50470'
    - cert_name: {{ symphony_pki_wildcard }}
    - hostname: {{ host }}
    - port: 50470
{% endif %} # stype_list

{% if 'hmaster' in stype_list and not ha_namenode %}
hadoop_secondary_namenode_50091:
  certs_test.vault_socket:
    - name: 'hadoop_secondary_namenode_50091'
    - cert_name: {{ symphony_pki_wildcard }}
    - hostname: localhost
    - port: 50091
{% endif %} # stype_list

{% if 'hmaster' in stype_list and ha_namenode %}
hbase_master_60010:
  certs_test.vault_socket:
    - name: 'hbase_master_60010'
    - cert_name: {{ symphony_pki_wildcard }}
    - hostname: localhost
    - port: 60010
{% endif %} # stype_list

{% if 'hslave' in stype_list %}
hadoop_datanode_50475:
  certs_test.vault_socket:
    - name: 'hadoop_secondary_namenode_50475'
    - cert_name: {{ symphony_pki_wildcard }}
    - hostname: {{ host }}
    - port: 50475

hbase_region_server_60030:
  certs_test.vault_socket:
    - name: 'hbase_region_server_60030'
    - cert_name: {{ symphony_pki_wildcard }}
    - hostname: localhost
    - port: 60030
{% endif %} # stype_list

# Hadoop NodeManager,ResourceManager does not server certs

{% if 'tomcat' in stype_list %}
sbe_aggregated_healthcheck:
  cmd.run:
    - name: curl -sk https://localhost:8443/webcontroller/HealthCheck/aggregated | jq | if grep false; then echo "Aggregated healthcheck failed!"; false else echo "Aggregated healthcheck passed!"; true; fi
{% endif %} # stype_list
