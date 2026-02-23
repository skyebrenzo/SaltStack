{% from 'common/env_vars.sls' import env,sroles %}
{% from 'common/users/inc.sls' import devops_users,sbe_users,qa_users,
                                      gid_devops,gid_sbe,gid_sfe,gid_qa,gid_services %}


{##############################################################################}
{# add service groups #}
{##############################################################################}

common_services_groups:
  group.present:
    - name: services
    - gid: {{ gid_services }}
    - addusers:
{% if sroles == 'zookeeper' or 'zookeeper' in sroles %}
      - zookeeper
{% endif %}
{% if sroles == 'mongo' or 'mongo' in sroles %}
      - mongod
{% endif %}
{% if sroles == 'kafka' or 'kafka' in sroles %}
      - kafka
{% endif %}
{% if sroles == 'solr' or 'solr' in sroles %}
      - solr
{% endif %}
{% if sroles == 'hmaster' or 'hmaster' in sroles or sroles == 'hslave' or 'hslave' in sroles %}
      - hadoop
      - hbase
{% endif %}
{% if sroles == 'tomcat' or 'tomcat' in sroles %}
      - tomcat
{% endif %}
{% if sroles == 'elasticsearch' or 'elasticsearch' in sroles %}
      - elasticsearch
{% endif %}
{% if sroles == 'logstash' or 'logstash' in sroles %}
      - logstash
{% endif %}
{% if sroles == 'kibana' or 'kibana' in sroles %}
      - kibana
{% endif %}
{% if sroles == 'nginx' or 'nginx' in sroles %}
      - nginx
{% endif %}
{% if sroles == 'log_aggregator' or 'log_aggregator' in sroles %}
      - centos
{% endif %}

