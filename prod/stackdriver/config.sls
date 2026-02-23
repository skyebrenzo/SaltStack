#----------------------------------------------------------------------------
# Import Stackdriver Account Configs
#----------------------------------------------------------------------------

{%
  from 'stackdriver/files/common_vars.jinja' import
    stype,
    with context
%}

{% if stype == 'nginx' or 'nginx' in stype or stype == 'tomcat' or 'tomcat' in stype %}

{%
  from 'stackdriver/files/common_vars.jinja' import
    pod_defaults,
    cloud_provider,
    stype,
    host,
    pod_name,
    fqdn,
    user,
    group,
    performance_analytics_project_id,
    performance_analytics_private_key_id,
    performance_analytics_private_key,
    performance_analytics_client_email,
    performance_analytics_client_id,
    performance_analytics_token_uri,
    performance_analytics_auth_uri,
    performance_analytics_auth_provider_x509_cert_url,
    performance_analytics_client_x509_cert_url,
    zk_logs_dir
    with context
%}

# Escape the "\n" special characters in the private key. #}
{#
{% set stackdriver_private_key = stackdriver_private_key.replace("\n", "\\\\n") %}
#}

# Escape the "\n" special characters in the private key. #}
{% set performance_analytics_private_key = performance_analytics_private_key.replace("\n", "\\\\n") %}



#----------------------------------------------------------------------------
# Config Stackdriver Account
#
# !!!!Disabled
#
#----------------------------------------------------------------------------
{#
google_fluentd_account_setup:
  file.managed:
    - name: /etc/google/auth/application_default_credentials.json
    - source: salt://stackdriver/files/application_default_credentials.json.jinja
    - template: jinja
    - makedirs: True
    - user: {{ user }}
    - group: {{ group }}
    - mode: 400
    - replace : True
    - defaults:
        stackdriver_type: {{ stackdriver_type }}
        stackdriver_project_id: {{ stackdriver_project_id }}
        stackdriver_private_key_id: {{ stackdriver_private_key_id }}
        stackdriver_private_key: "{{ stackdriver_private_key }}"
        stackdriver_client_email: {{ stackdriver_client_email }}
        stackdriver_client_id: {{ stackdriver_client_id }}
        stackdriver_token_uri: {{ stackdriver_token_uri }}
        stackdriver_auth_uri: {{ stackdriver_auth_uri }}
        stackdriver_auth_provider_x509_cert_url: {{ stackdriver_auth_provider_x509_cert_url }}
        stackdriver_client_x509_cert_url: {{ stackdriver_client_x509_cert_url }}
#}

#----------------------------------------------------------------------------
# Config Performance Analytics Account
#----------------------------------------------------------------------------

google_fluentd_performance_analytics_account_setup:
  file.managed:
    - name: /etc/google/auth/performance_analytics_credentials.json
    - source: salt://stackdriver/files/performance_analytics_credentials.json.jinja
    - template: jinja
    - makedirs: True
    - user: {{ user }}
    - group: {{ group }}
    - mode: 400
    - replace : True
    - defaults:
        performance_analytics_project_id: {{ performance_analytics_project_id }}
        performance_analytics_private_key_id: {{ performance_analytics_private_key_id }}
        performance_analytics_private_key: "{{ performance_analytics_private_key }}"
        performance_analytics_client_email: {{ performance_analytics_client_email }}
        performance_analytics_client_id: {{ performance_analytics_client_id }}
        performance_analytics_token_uri: {{ performance_analytics_token_uri }}
        performance_analytics_auth_uri: {{ performance_analytics_auth_uri }}
        performance_analytics_auth_provider_x509_cert_url: {{ performance_analytics_auth_provider_x509_cert_url }}
        performance_analytics_client_x509_cert_url: {{ performance_analytics_client_x509_cert_url }}


#----------------------------------------------------------------------------
# Copy all the fluentd config files
#
# !!!!Disabled
#
#----------------------------------------------------------------------------

google_fluentd_base_config:
  file.managed:
    - template: jinja
    - name: /etc/google-fluentd/google-fluentd.conf
    - source: salt://stackdriver/files/google-fluentd.conf.jinja
    - makedirs: True
    - user: {{ user }}
    - group: {{ group }}
    - mode: 640
    - replace : True
    - defaults:
        pod_name: {{ pod_name }}
        host: {{ host }}
        cloud_provider: {{ cloud_provider }}
{#
{% if 'docker' not in stype %}
google_fluentd_syslog_config:
  file.managed:
    - template: jinja
    - name: /etc/google-fluentd/config.d/syslog.conf
    - source: salt://stackdriver/files/syslog.conf.jinja
    - makedirs: True
    - user: {{ user }}
    - group: {{ group }}
    - mode: 640
    - replace : True
    - defaults:
        pod_name: {{ pod_name }}
{% endif %}

{% if stype == 'docker' or 'docker' in stype %}
google_fluentd_docker_daemon_config:
  file.managed:
    - name: /etc/docker/daemon.json
    - source: salt://stackdriver/files/daemon.json.jinja
    - makedirs: True
    - user: {{ user }}
    - group: {{ group }}
    - mode: 640
    - replace : True
{% endif %}

{% if stype == 'docker' or 'docker' in stype %}
google_fluentd_docker_config:
  file.managed:
    - template: jinja
    - name: /etc/google-fluentd/config.d/docker.conf
    - source: salt://stackdriver/files/docker.conf.jinja
    - makedirs: True
    - user: {{ user }}
    - group: {{ group }}
    - mode: 640
    - replace : True
    - defaults:
        pod_name: {{ pod_name }}
{% endif %}

{% if stype == 'hslave' or 'hslave' in stype or stype == 'hmaster' or 'hmaster' in stype %}
google_fluentd_hbase_config:
  file.managed:
    - template: jinja
    - name: /etc/google-fluentd/config.d/hbase.conf
    - source: salt://stackdriver/files/hbase.conf.jinja
    - makedirs: True
    - user: {{ user }}
    - group: {{ group }}
    - mode: 640
    - replace : True
    - defaults:
        fqdn: {{ fqdn }}

google_fluentd_hadoop_config:
  file.managed:
    - template: jinja
    - name: /etc/google-fluentd/config.d/hadoop.conf
    - source: salt://stackdriver/files/hadoop.conf.jinja
    - makedirs: True
    - user: {{ user }}
    - group: {{ group }}
    - mode: 640
    - replace : True
    - defaults:
        fqdn: {{ fqdn }}
{% endif %}

{% if stype == 'solr' or 'solr' in stype %}
google_fluentd_solr_config:
  file.managed:
    - template: jinja
    - name: /etc/google-fluentd/config.d/solr.conf
    - source: salt://stackdriver/files/solr.conf.jinja
    - makedirs: True
    - user: {{ user }}
    - group: {{ group }}
    - mode: 640
    - replace : True
    - defaults:
        pod_name: {{ pod_name }}
{% endif %}

{% if stype == 'zookeeper' or 'zookeeper' in stype %}
google_fluentd_zookeeper_config:
  file.managed:
    - template: jinja
    - name: /etc/google-fluentd/config.d/zookeeper.conf
    - source: salt://stackdriver/files/zookeeper.conf.jinja
    - makedirs: True
    - user: {{ user }}
    - group: {{ group }}
    - mode: 640
    - replace : True
    - defaults:
        pod_name: {{ pod_name }}
        zk_logs_dir: {{ zk_logs_dir }}
{% endif %}

{% if stype == 'elasticsearch' or 'elasticsearch' in stype %}
google_fluentd_elasticsearch_config:
  file.managed:
    - template: jinja
    - name: /etc/google-fluentd/config.d/elasticsearch.conf
    - source: salt://stackdriver/files/elasticsearch.conf.jinja
    - makedirs: True
    - user: {{ user }}
    - group: {{ group }}
    - mode: 640
    - replace : True
    - defaults:
        pod_name: {{ pod_name }}
{% endif %}

{% if stype == 'mongo' or 'mongo' in stype %}
google_fluentd_mongodb_config:
  file.managed:
    - template: jinja
    - name: /etc/google-fluentd/config.d/mongodb.conf
    - source: salt://stackdriver/files/mongodb.conf.jinja
    - makedirs: True
    - user: {{ user }}
    - group: {{ group }}
    - mode: 640
    - replace : True
    - defaults:
        pod_name: {{ pod_name }}
{% endif %}

{% if stype == 'nginx' or 'nginx' in stype %}
google_fluentd_nginx_config:
  file.managed:
    - template: jinja
    - name: /etc/google-fluentd/config.d/nginx.conf
    - source: salt://stackdriver/files/nginx.conf.jinja
    - makedirs: True
    - user: {{ user }}
    - group: {{ group }}
    - mode: 640
    - replace : True
    - defaults:
        pod_name: {{ pod_name }}
{% endif %}

{% if stype == 'xpod' or 'xpod' in stype %}
google_fluentd_xpod_config:
  file.managed:
    - template: jinja
    - name: /etc/google-fluentd/config.d/xpod.conf
    - source: salt://stackdriver/files/xpod.conf.jinja
    - makedirs: True
    - user: {{ user }}
    - group: {{ group }}
    - mode: 640
    - replace : True
    - defaults:
        pod_name: {{ pod_name }}
{% endif %}

{% if stype == 'tomcat' or 'tomcat' in stype %}
google_fluentd_tomcatd_config:
  file.managed:
    - template: jinja
    - name: /etc/google-fluentd/config.d/tomcat.conf
    - source: salt://stackdriver/files/tomcat.conf.jinja
    - makedirs: True
    - user: {{ user }}
    - group: {{ group }}
    - mode: 640
    - replace : True
    - defaults:
        pod_name: {{ pod_name }}
{% endif %}

{% if stype == 'ensds' or 'ensds' in stype %}
google_fluentd_ensds_config:
  file.managed:
    - template: jinja
    - name: /etc/google-fluentd/config.d/ensds.conf
    - source: salt://stackdriver/files/ensds.jinja
    - makedirs: True
    - user: {{ user }}
    - group: {{ group }}
    - mode: 640
    - replace : True
    - defaults:
        pod_name: {{ pod_name }}
{% endif %}

{% if stype == 'ensrapi' or 'ensrapi' in stype %}
google_fluentd_ensrapi_config:
  file.managed:
    - template: jinja
    - name: /etc/google-fluentd/config.d/ensrapi.conf
    - source: salt://stackdriver/files/ensrapi.jinja
    - makedirs: True
    - user: {{ user }}
    - group: {{ group }}
    - mode: 640
    - replace : True
    - defaults:
        pod_name: {{ pod_name }}
{% endif %}

{% if stype == 'powerdns' or 'powerdns' in stype %}
google_fluentd_powerdns_config:
  file.managed:
    - template: jinja
    - name: /etc/google-fluentd/config.d/powerdns.conf
    - source: salt://stackdriver/files/powerdns.jinja
    - makedirs: True
    - user: {{ user }}
    - group: {{ group }}
    - mode: 640
    - replace : True
    - defaults:
        pod_name: {{ pod_name }}
{% endif %}

{% if stype == 'dnsforwarder' or 'dnsforwarder' in stype %}
google_fluentd_dnsforwarder_config:
  file.managed:
    - template: jinja
    - name: /etc/google-fluentd/config.d/dnsforwarder.conf
    - source: salt://stackdriver/files/dnsforwarder.jinja
    - makedirs: True
    - user: {{ user }}
    - group: {{ group }}
    - mode: 640
    - replace : True
    - defaults:
        pod_name: {{ pod_name }}
{% endif %}

#}

google_fluentd_move_directories_to_data:
  cmd.run:
    - name: mv -n /etc/google-fluentd /data/google-fluentd

{% if stype == 'docker' or 'docker' in stype %}
google_fluentd_set_start_config_to_data_docker:
  cmd.run:
    - name: sed -i "s/etc/data/g" /usr/sbin/google-fluentd
{% else %}
google_fluentd_set_start_config_to_data:
  cmd.run:
    - name: sed -i "s/etc/data/g" /sbin/google-fluentd
{% endif %}

google_fluentd_stop:
  service.dead:
    - name: google-fluentd

google_fluentd_restart:
  service.running:
    - name: google-fluentd

{% endif -%}
