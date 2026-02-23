{% from 'monitor/datadog/inc.sls' import config_folder,config_file,datadog,api_key,datadog_enable,gcp_account,datadog_metrics_settings,file_permission_mode,hz_install,dlp_rpm_install,datadog_checks_settings,vanity_name,target_group,artifactory_user,artifactory_pswd,artifactory_repo,check_ping_file,check_ping_name,check_ping_path,pip_path,atlas_migrated,datadog_extra_pkg_dir,check_hbase_regionserver_file,check_hbase_master_file,check_hbase_regionserver_checksum,check_hbase_master_checksum,check_ping_checksum,check_hbase_master_path,check_hbase_regionserver_path,check_hbase_master_name,check_hbase_regionserver_name,check_ping_name,check_hbase_regionserver_version,check_hbase_master_version,check_ping_version,api_key_gcp,api_salt_key_gcp %}

{% from 'common/env_vars.sls' import pod_short,pod_env,pod_name,cloud_provider,hostname,domain,pod_config,pod_region,stype,stype_list %}
{% set topology = salt['pillar.get'](pod_config + ':topology','ca_1x1') %}

{% if datadog_enable %} # Install only if enabled in the environment
{% set keymanager = salt['pillar.get'](pod_config + ':install_keymanager', True) -%}

{% if cloud_provider == "aws" %}
    {% set provider_account = salt['pillar.get'](pod_config + ':AWS_PROFILE','N/A') -%}
{% elif cloud_provider == "gce" %}
    # Need "gcp" not "gce" else it will deduplicate hosts saw by gcp integration resulting in billing issue 
    {% set cloud_provider = "gcp" %}
    {% set provider_account = gcp_account[pod_env] -%}
{% else %}
    {% set provider_account = "NA" -%}
{% endif %}

{% set units = ["auditd.service","crond.service","datadog-agent-process.service","datadog-agent-trace.service","datadog-agent.service","sssd.service","salt-minion.service","ntpd.service","rsyslog.service","SplunkForwarder.service","sshd.service"] -%}

{% if stype == 'tomcat' or 'tomcat' in stype -%}
  {% do units.append("tomcat.service") -%}
{% endif -%}

{% if stype == 'zookeeper' or 'zookeeper' in stype -%}
  {% do units.append("zookeeper.service") -%}
{% endif -%}

{% if ((stype == 'mongo' or 'mongo' in stype) and atlas_migrated == False) -%}
  {% do units.append("mongod.service") -%}
{% endif -%}

{% if stype == 'solr' or 'solr' in stype -%}
   {% do units.append("solr.service") -%}
{% endif -%}

{% if stype == 'nginx' or 'nginx' in stype -%}
  {% do units.append("nginx.service") -%}
{% endif -%}

{% if stype == 'xpod' or 'xpod' in stype -%}
   {% set xpod_server = salt['grains.get']('xpod_server', False) -%}
   {% set xpod_client = salt['grains.get']('xpod_client', False) -%}
   {% if xpod_server -%}
      {% do units.append("xpod-server.service") -%}
    {% else -%}
      {% do units.append("xpod-client.service") -%}
    {% endif -%}
{% endif -%}

{% if stype == 'elasticsearch' or 'elasticsearch' in stype -%}
  {% do units.append("elasticsearch.service") -%}
{% endif -%}

{% if 'logstash' in stype -%}
  {% do units.append("logstash.service") -%}
   {% if pod_env in ['uat', 'prod','stage'] -%}
    {% do units.append("SplunkForwarder.service") -%}
  {% endif -%}
{% endif -%}

{% if stype == 'strongswan' or 'strongswan' in stype -%}
  {% do units.append("strongswan.service") -%}
{% endif -%}

include:
  - salt_minion.python
  - .config_checks

datadog_yaml_installed:
    file.managed:
        - name: {{ '%s/%s'|format(config_folder, config_file)}}
        - source: salt://monitor/datadog/files/datadog.yaml.jinja
        - user: {{ datadog.config.user }}
        - group: {{ datadog.config.group }}
        - mode: {{ file_permission_mode }}
        - template: jinja
        - defaults:
            api_key: {{ api_key }}
            api_key_gcp: {{ api_key_gcp }}
            hostname: {{ hostname }}.{{ domain }}
            pod_name: {{ pod_name }}
            client: {{ pod_short }}
            provider: {{ cloud_provider }}
            region: {{ pod_region }}
            topology: {{ topology }}
            env: {{ pod_env }}
            provider_account: {{ provider_account}}
            target_group: {{ target_group }}

datadog_systemd_confd_dir:
    file.directory:
        - name: {{ datadog_metrics_settings.systemd.config_folder }}
        - user: {{ datadog.config.user }}
        - group: {{ datadog.config.group }}
        - dir_mode: 0755
        - makedirs: True
        - recurse:
            - user
            - group

datadog_systemd_confd_installed:
    file.managed:
        - name: {{ '%s/%s'|format(datadog_metrics_settings.systemd.config_folder, datadog_metrics_settings.systemd.config_file) }}
        - source: salt://monitor/datadog/files/systemd.yaml.jinja
        - user: {{ datadog.config.user }}
        - group: {{ datadog.config.group }}
        - mode: {{ file_permission_mode }}
        - template: jinja
        - defaults:
            units: {{ units }}

datadog_extrapackage_dir:
    file.directory:
        - name: {{ datadog_extra_pkg_dir  }}
        - user: {{ datadog.config.user }}
        - group: {{ datadog.config.group }}
        - dir_mode: 0755
        - makedirs: True
        - recurse:
            - user
            - group

#=========================================================
#   Configuring tomcat metrics
#=========================================================
{% if ( stype == 'tomcat' or 'tomcat' in stype )  %}

datadog_tomcat_confd_dir:
    file.directory:
        - name: {{ datadog_metrics_settings.tomcat.config_folder }}
        - user: {{ datadog.config.user }}
        - group: {{ datadog.config.group }}
        - dir_mode: 0755
        - makedirs: True
        - recurse:
            - user
            - group

datadog_hystrix_dlp_confd_dir:
    file.directory:
        - name: {{ datadog_metrics_settings.dlp_hystrix.config_folder }}
        - user: {{ datadog.config.user }}
        - group: {{ datadog.config.group }}
        - dir_mode: 0755
        - makedirs: True
        - recurse:
            - user
            - group

datadog_malware_dlp_confd_dir:
    file.directory:
        - name: {{ datadog_metrics_settings.dlp_malware_scanner.config_folder }}
        - user: {{ datadog.config.user }}
        - group: {{ datadog.config.group }}
        - dir_mode: 0755
        - makedirs: True
        - recurse:
            - user
            - group


datadog_keymanager_oncloud_confd_dir:
    file.directory:
        - name: {{ datadog_metrics_settings.oncloud_km.config_folder }}
        - user: {{ datadog.config.user }}
        - group: {{ datadog.config.group }}
        - dir_mode: 0755
        - makedirs: True
        - recurse:
            - user
            - group

datadog_keymanager_oncloud_confd_installed:
    file.managed:
        - name: {{ '%s/%s'|format(datadog_metrics_settings.oncloud_km.config_folder, datadog_metrics_settings.oncloud_km.config_file) }}
        - source: salt://monitor/datadog/files/km.yaml.jinja
        - user: {{ datadog.config.user }}
        - group: {{ datadog.config.group }}
        - mode: {{ file_permission_mode }}
        - template: jinja
        - defaults:
            hostname: {{ hostname }}.{{ domain }}
            service_name: {{ datadog_metrics_settings.oncloud_km.service_name }}
            jmx_port: {{ datadog_metrics_settings.oncloud_km.jmx_port }}


datadog_container_connect_dlp_confd_dir:
    file.directory:
        - name: {{ datadog_metrics_settings.dlp_container_connect.config_folder }}
        - user: {{ datadog.config.user }}
        - group: {{ datadog.config.group }}
        - dir_mode: 0755
        - makedirs: True
        - recurse:
            - user
            - group

datadog_tomcat_confd_installed:
    file.managed:
        - name: {{ '%s/%s'|format(datadog_metrics_settings.tomcat.config_folder, datadog_metrics_settings.tomcat.config_file) }}
        - source: salt://monitor/datadog/files/tomcat.yaml.jinja
        - user: {{ datadog.config.user }}
        - group: {{ datadog.config.group }}
        - mode: {{ file_permission_mode }}
        - template: jinja
        - defaults:
            hostname: {{ hostname }}.{{ domain }}
            service_name: {{ datadog_metrics_settings.tomcat.service_name }}
            jmx_port: {{ datadog_metrics_settings.tomcat.jmx_port }}

datadog_tomcat_metric_installed:
    file.managed:
        - name: {{ '%s/%s'|format(datadog_metrics_settings.tomcat.config_folder, datadog_metrics_settings.tomcat.metric_file) }}
        - source: salt://monitor/datadog/files/tomcat_metric.jinja
        - user: {{ datadog.config.user }}
        - group: {{ datadog.config.group }}
        - mode: {{ file_permission_mode }}
        - template: jinja

datadog_dlp_hystrix_confd_installed:
    file.managed:
        - name: {{ '%s/%s'|format(datadog_metrics_settings.dlp_hystrix.config_folder, datadog_metrics_settings.dlp_hystrix.config_file) }}
        - source: salt://monitor/datadog/files/dlp_hystrix.yaml.jinja
        - user: {{ datadog.config.user }}
        - group: {{ datadog.config.group }}
        - mode: {{ file_permission_mode }}
        - template: jinja
        - defaults:
            hostname: {{ hostname }}.{{ domain }}
            pod_name: {{ pod_name }}
            service_name: {{ datadog_metrics_settings.dlp_hystrix.service_name }}
            jmx_port: {{ datadog_metrics_settings.dlp_hystrix.jmx_port }}

datadog_dlp_malware_confd_installed:
    file.managed:
        - name: {{ '%s/%s'|format(datadog_metrics_settings.dlp_malware_scanner.config_folder, datadog_metrics_settings.dlp_malware_scanner.config_file) }}
        - source: salt://monitor/datadog/files/dlp_malware_scanner.yaml.jinja
        - user: {{ datadog.config.user }}
        - group: {{ datadog.config.group }}
        - mode: {{ file_permission_mode }}
        - template: jinja
        - defaults:
            hostname: {{ hostname }}.{{ domain }}
            pod_name: {{ pod_name }}
            service_name: {{ datadog_metrics_settings.dlp_malware_scanner.service_name }}
            jmx_port: {{ datadog_metrics_settings.dlp_malware_scanner.jmx_port }}

datadog_dlp_container_connect_confd_installed:
    file.managed:
        - name: {{ '%s/%s'|format(datadog_metrics_settings.dlp_container_connect.config_folder, datadog_metrics_settings.dlp_container_connect.config_file) }}
        - source: salt://monitor/datadog/files/dlp_container_connect.yaml.jinja
        - user: {{ datadog.config.user }}
        - group: {{ datadog.config.group }}
        - mode: {{ file_permission_mode }}
        - template: jinja
        - defaults:
            hostname: {{ hostname }}.{{ domain }}
            pod_name: {{ pod_name }}
            service_name: {{ datadog_metrics_settings.dlp_container_connect.service_name }}
            jmx_port: {{ datadog_metrics_settings.dlp_container_connect.jmx_port }}



{% if dlp_rpm_install  %}

datadog_dlp_api_confd_dir:
    file.directory:
        - name: {{ datadog_metrics_settings.dlp_api.config_folder }}
        - user: {{ datadog.config.user }}
        - group: {{ datadog.config.group }}
        - dir_mode: 0755
        - makedirs: True
        - recurse:
            - user
            - group

datadog_dlp_api_confd_installed:
    file.managed:
        - name: {{ '%s/%s'|format(datadog_metrics_settings.dlp_api.config_folder, datadog_metrics_settings.dlp_api.config_file) }}
        - source: salt://monitor/datadog/files/dlp_api.yaml.jinja
        - user: {{ datadog.config.user }}
        - group: {{ datadog.config.group }}
        - mode: {{ file_permission_mode }}
        - template: jinja
        - defaults:
            hostname: {{ hostname }}.{{ domain }}
            service_name: {{ datadog_metrics_settings.dlp_api.service_name }}
            jmx_port: {{ datadog_metrics_settings.dlp_api.jmx_port }}
{% endif %}

{% endif %}

#=========================================================
#   Configuring xpod metrics
#=========================================================

{% if ( stype == 'xpod' or 'xpod' in stype )  %}
{% set xpod_client = salt['grains.get']('xpod_client', False) -%}

{% if xpod_client  %}

datadog_xpod_confd_dir:
    file.directory:
        - name: {{ datadog_metrics_settings.xpod.config_folder }}
        - user: {{ datadog.config.user }}
        - group: {{ datadog.config.group }}
        - dir_mode: 0755
        - makedirs: True
        - recurse:
            - user
            - group

datadog_xpod_confd_installed:
    file.managed:
        - name: {{ '%s/%s'|format(datadog_metrics_settings.xpod.config_folder, datadog_metrics_settings.xpod.config_file) }}
        - source: salt://monitor/datadog/files/xpod.yaml.jinja
        - user: {{ datadog.config.user }}
        - group: {{ datadog.config.group }}
        - mode: {{ file_permission_mode }}
        - template: jinja
        - defaults:
            hostname: {{ hostname }}.{{ domain }}
            service_name: {{ datadog_metrics_settings.xpod.service_name }}
            jmx_port: {{ datadog_metrics_settings.xpod.jmx_port }}
            xpod_jar_location: {{ datadog_metrics_settings.xpod.xpod_jar_location }}

{% endif %}

{% if xpod_server  %}

datadog_xpod_server_confd_dir:
    file.directory:
        - name: {{ datadog_metrics_settings.xpod_server.config_folder }}
        - user: {{ datadog.config.user }}
        - group: {{ datadog.config.group }}
        - dir_mode: 0755
        - makedirs: True
        - recurse:
            - user
            - group

datadog_xpod_server_confd_installed:
    file.managed:
        - name: {{ '%s/%s'|format(datadog_metrics_settings.xpod_server.config_folder, datadog_metrics_settings.xpod_server.config_file) }}
        - source: salt://monitor/datadog/files/xpod_server_metric.yaml.jinja
        - user: {{ datadog.config.user }}
        - group: {{ datadog.config.group }}
        - mode: {{ file_permission_mode }}
        - template: jinja

datadog_xpod_server_metric_script_installed:
    file.managed:
        - name: {{ datadog_metrics_settings.xpod_server.metric_script }}
        - source: salt://monitor/datadog/files/checks/check_jolokia_metrics.py
        - user: {{ datadog.config.user }}
        - group: {{ datadog.config.group }}
        - mode: {{ file_permission_mode }}

{% endif %}

{% endif %}

#=========================================================
#  Configuring Hazelcast metrics
#=========================================================
{% if stype == 'hazelcast' or 'hazelcast' in stype or hz_install -%}

datadog_hz_confd_dir:
    file.directory:
        - name: {{ datadog_metrics_settings.hazelcast.config_folder }}
        - user: {{ datadog.config.user }}
        - group: {{ datadog.config.group }}
        - dir_mode: 0755
        - makedirs: True
        - recurse:
            - user
            - group

#Add metrics collection for hazelcast
datadog_hz_confd_installed:
    file.managed:
        - name: {{ '%s/%s'|format(datadog_metrics_settings.hazelcast.config_folder, datadog_metrics_settings.hazelcast.config_file) }}
        - source: salt://monitor/datadog/files/hazelcast.yaml.jinja
        - user: {{ datadog.config.user }}
        - group: {{ datadog.config.group }}
        - mode: {{ file_permission_mode }}
        - template: jinja
        - defaults:
            hostname: {{ hostname }}.{{ domain }}
            service_name: {{ datadog_metrics_settings.hazelcast.service_name }}
            jmx_port: {{ datadog_metrics_settings.hazelcast.jmx_port }}

# Default hz metrics, part of the integration goes here
datadog_hz_metric_installed:
    file.managed:
        - name: {{ '%s/%s'|format(datadog_metrics_settings.hazelcast.config_folder, datadog_metrics_settings.hazelcast.metric_file) }}
        - source: salt://monitor/datadog/files/hazelcast_metric.jinja
        - user: {{ datadog.config.user }}
        - group: {{ datadog.config.group }}
        - mode: {{ file_permission_mode }}
        - template: jinja
        - defaults:
            hostname: {{ hostname }}.{{ domain }}

{% endif %}

#========================================================
# Configure Mongo metrics
#========================================================
{% if ((stype == 'mongo' or 'mongo' in stype) and atlas_migrated == False) -%}

# Reading credentials from vault secret engine
{% set mongo_dd_user = salt['secrets.get']('pods-common/datadog')['mongo_dd_user'] %}
{% set mongo_dd_password = salt['secrets.get']('pods-common/datadog')['mongo_dd_password'] %}

# Creating a js file to create the dd user in the admin db
datadog_mongo_user_script:
  file.managed:
    - name: {{ datadog_metrics_settings.mongo.mongo_dd_script }}
    - source: salt://monitor/datadog/files/mongo_add_user.js.jinja
    - mode: 644
    - template: jinja
    - user: {{ datadog_metrics_settings.mongo.user }}
    - group: {{ datadog_metrics_settings.mongo.group }}
    - defaults:
            username: {{ mongo_dd_user }}
            password: {{ mongo_dd_password }}

## Create the user in mongo admin collection
datadog_mongo_user_creation:
  cmd.run:
    - shell: /bin/bash
    - name: {{ datadog_metrics_settings.mongo.mongo_exe }} $(hostname):27017/{{ datadog_metrics_settings.mongo.mongo_collection_name }} --ssl --sslAllowInvalidCertificates {{ datadog_metrics_settings.mongo.mongo_dd_script }}
    - runas: {{ datadog_metrics_settings.mongo.user }}
    - onlyif: |
        [ "{{ hostname }}.{{ domain }}:27017" == $({{ datadog_metrics_settings.mongo.mongo_exe }} $(hostname):27017/maestro --ssl --sslAllowInvalidCertificates --quiet --eval "db.isMaster().primary") ] ||
        [ "{{ hostname }}:27017" == $({{ datadog_metrics_settings.mongo.mongo_exe }} $(hostname):27017/maestro --ssl --sslAllowInvalidCertificates --quiet --eval "db.isMaster().primary") ]

datadog_mongo_confd_dir:
    file.directory:
        - name: {{ datadog_metrics_settings.mongo.config_folder }}
        - user: {{ datadog.config.user }}
        - group: {{ datadog.config.group }}
        - dir_mode: 0755
        - makedirs: True
        - recurse:
            - user
            - group

datadog_mongo_confd_installed:
    file.managed:
        - name: {{ '%s/%s'|format(datadog_metrics_settings.mongo.config_folder, datadog_metrics_settings.mongo.config_file) }}
        - source: salt://monitor/datadog/files/mongo.yaml.jinja
        - user: {{ datadog.config.user }}
        - group: {{ datadog.config.group }}
        - mode: {{ file_permission_mode }}
        - template: jinja
        - defaults:
            username: {{ mongo_dd_user }}
            password: {{ mongo_dd_password }}
            service_name: {{ datadog_metrics_settings.mongo.service_name }}
            mongo_port: {{ datadog_metrics_settings.mongo.mongo_port }}
            mongo_collection_name: {{ datadog_metrics_settings.mongo.mongo_collection_name }}

{% endif %}

#=========================================================
#   Configuring nginx metrics
#=========================================================
{% if stype == 'nginix' or 'nginx' in stype -%}

datadog_nginx_confd_dir:
    file.directory:
        - name: {{ datadog_metrics_settings.nginx.config_folder }}
        - user: {{ datadog.config.user }}
        - group: {{ datadog.config.group }}
        - dir_mode: 0755
        - makedirs: True
        - recurse:
            - user
            - group

datadog_nginx_confd_installed:
    file.managed:
        - name: {{ '%s/%s'|format(datadog_metrics_settings.nginx.config_folder, datadog_metrics_settings.nginx.config_file) }}
        - source: salt://monitor/datadog/files/nginx.yaml.jinja
        - user: {{ datadog.config.user }}
        - group: {{ datadog.config.group }}
        - mode: {{ file_permission_mode }}
        - template: jinja
        - defaults:
            nginx_status_port: {{ datadog_metrics_settings.nginx.nginx_status_port }}
            nginx_host: {{ datadog_metrics_settings.nginx.nginx_host }}
            service_name: {{ datadog_metrics_settings.nginx.service_name }}

{% endif %}

#=========================================================
#   Configuring zookeeper metrics
#=========================================================
{% if ( stype == 'zookeeper' or 'zookeeper' in stype )  %}

datadog_zk_confd_dir:
    file.directory:
        - name: {{ datadog_metrics_settings.zk.config_folder }}
        - user: {{ datadog.config.user }}
        - group: {{ datadog.config.group }}
        - dir_mode: 0755
        - makedirs: True
        - recurse:
            - user
            - group

datadog_zk_confd_installed:
    file.managed:
        - name: {{ '%s/%s'|format(datadog_metrics_settings.zk.config_folder, datadog_metrics_settings.zk.config_file) }}
        - source: salt://monitor/datadog/files/zk.yaml.jinja
        - user: {{ datadog.config.user }}
        - group: {{ datadog.config.group }}
        - mode: {{ file_permission_mode }}
        - template: jinja
        - defaults:
            hostname: {{ hostname }}.{{ domain }}
            service_name: {{ datadog_metrics_settings.zk.service_name }}
            zk_port: {{ datadog_metrics_settings.zk.port }}

{% endif %}

#=========================================================
#   Configuring solr metrics
#=========================================================
{% if ( stype == 'solr' or 'solr' in stype  )  %}

datadog_solr_confd_dir:
    file.directory:
        - name: {{ datadog_metrics_settings.solr.config_folder }}
        - user: {{ datadog.config.user }}
        - group: {{ datadog.config.group }}
        - dir_mode: 0755
        - makedirs: True
        - recurse:
            - user
            - group

datadog_solr_confd_installed:
    file.managed:
        - name: {{ '%s/%s'|format(datadog_metrics_settings.solr.config_folder, datadog_metrics_settings.solr.config_file) }}
        - source: salt://monitor/datadog/files/solr.yaml.jinja
        - user: {{ datadog.config.user }}
        - group: {{ datadog.config.group }}
        - mode: {{ file_permission_mode }}
        - template: jinja
        - defaults:
            hostname: {{ hostname }}.{{ domain }}
            service_name: {{ datadog_metrics_settings.solr.service_name }}
            solr_port: {{ datadog_metrics_settings.solr.port }}

datadog_solr_metrics_installed:
    file.managed:
        - name: {{ '%s/%s'|format(datadog_metrics_settings.solr.config_folder, datadog_metrics_settings.solr.metric_file) }}
        - source: salt://monitor/datadog/files/solr_metrics.yaml.jinja
        - user: {{ datadog.config.user }}
        - group: {{ datadog.config.group }}
        - mode: {{ file_permission_mode }}
        - template: jinja

{% endif %}

#=========================================================
#   Configuring hadoop metrics
#   Namenode is running only on 2 nodes in the cluster
#   Datanode runs on all the hadoop nodes
#=========================================================
{% set ha_namenode_status = salt['pillar.get'](pod_config + ':ha_namenode',False) -%}
{% set enable_namenode = False %}

{% if ha_namenode_status == True -%}

    {% set ha_nn1 = salt['pillar.get'](pod_config + ':ha_nn1') -%}
    {% set ha_nn2 = salt['pillar.get'](pod_config + ':ha_nn2') -%}
    {% if hostname == ha_nn1 or hostname == ha_nn2 -%}
        {% set enable_namenode = True %}
    {% endif %}

{% endif %}

{% if enable_namenode or 'hmaster' in stype_list %}
datadog_hdfs_namenode_confd_dir:
    file.directory:
        - name: {{ datadog_metrics_settings.hdfs_namenode.config_folder }}
        - user: {{ datadog.config.user }}
        - group: {{ datadog.config.group }}
        - dir_mode: 0755
        - makedirs: True
        - recurse:
            - user
            - group

datadog_hdfs_namenode_confd_installed:
    file.managed:
        - name: {{ '%s/%s'|format(datadog_metrics_settings.hdfs_namenode.config_folder, datadog_metrics_settings.hdfs_namenode.config_file) }}
        - source: salt://monitor/datadog/files/hdfs_namenode.yaml.jinja
        - user: {{ datadog.config.user }}
        - group: {{ datadog.config.group }}
        - mode: {{ file_permission_mode }}
        - template: jinja
        - defaults:
            hostname: {{ hostname }}.{{ domain }}
            service_name: {{ datadog_metrics_settings.hdfs_namenode.service_name }}
            hdfs_namenode_port: {{ datadog_metrics_settings.hdfs_namenode.port }}

{% endif %}

{% if 'hslave' in stype_list %}

datadog_hdfs_datanode_confd_dir:
    file.directory:
        - name: {{ datadog_metrics_settings.hdfs_datanode.config_folder }}
        - user: {{ datadog.config.user }}
        - group: {{ datadog.config.group }}
        - dir_mode: 0755
        - makedirs: True
        - recurse:
            - user
            - group

datadog_hdfs_datanode_confd_installed:
    file.managed:
        - name: {{ '%s/%s'|format(datadog_metrics_settings.hdfs_datanode.config_folder, datadog_metrics_settings.hdfs_datanode.config_file) }}
        - source: salt://monitor/datadog/files/hdfs_datanode.yaml.jinja
        - user: {{ datadog.config.user }}
        - group: {{ datadog.config.group }}
        - mode: {{ file_permission_mode }}
        - template: jinja
        - defaults:
            hostname: {{ hostname }}.{{ domain }}
            service_name: {{ datadog_metrics_settings.hdfs_datanode.service_name }}
            hdfs_datanode_port: {{ datadog_metrics_settings.hdfs_datanode.port }}

{% endif %}

#=========================================================
#   Configuring hbase metrics
#   All the hbase nodes have master and region server
#=========================================================
{% if 'hmaster' in stype_list or 'hslave' in stype_list  %} 
# master

datadog_hbase_master_http_confd_dir:
    file.directory:
        - name: {{ datadog_metrics_settings.hbase_master_http.config_folder }}
        - user: {{ datadog.config.user }}
        - group: {{ datadog.config.group }}
        - dir_mode: 0755
        - makedirs: True
        - recurse:
            - user
            - group

check_package_file_hbmaster:
  file.managed:
    - name: '{{ datadog_extra_pkg_dir }}/{{ check_hbase_master_file }}'
    - source: https://{{artifactory_user}}:{{artifactory_pswd}}@{{ check_hbase_master_path }}
    - user: root
    - group: root
    - mode: 644
    - hash_type: sha256
    - source_hash: {{ check_hbase_master_checksum }}
    - replace: true
    - unless: 'sha256sum -c <<< "{{ check_hbase_master_checksum }}  {{ datadog_extra_pkg_dir }}/{{ check_hbase_master_file }}"'


remove_pkg_hbmaster:
  cmd.run:
    - name: {{ pip_path }} uninstall --yes {{ check_hbase_master_name }}
    - require:
      - file: '{{ datadog_extra_pkg_dir }}/{{ check_hbase_master_file }}'


install_pkg_hbmaster:
  cmd.run:
    - name: datadog-agent integration install -w -r {{ datadog_extra_pkg_dir }}/{{ check_hbase_master_file }}
    - unless: ({{ pip_path }} show {{ check_hbase_master_name|replace("_", "-") }} | grep Version | grep -q {{ check_hbase_master_version }}
    - require:
      - file: '{{ datadog_extra_pkg_dir }}/{{ check_hbase_master_file }}'

pkg_file_chown_hbmaster:
    file.directory:
        - name: /opt/datadog-agent/embedded/lib/python3.8/site-packages/datadog_checks/{{check_hbase_master_name}}
        - user: {{ datadog.config.user }}
        - group: {{ datadog.config.group }}
        - recurse:
            - user
            - group

# regionserver

datadog_hbase_regionserver_http_confd_dir:
    file.directory:
        - name: {{ datadog_metrics_settings.hbase_regionserver_http.config_folder }}
        - user: {{ datadog.config.user }}
        - group: {{ datadog.config.group }}
        - dir_mode: 0755
        - makedirs: True
        - recurse:
            - user
            - group

datadog_hbase_regionserver_http_confd_installed:
    file.managed:
        - name: {{ '%s/%s'|format(datadog_metrics_settings.hbase_regionserver_http.config_folder, datadog_metrics_settings.hbase_regionserver_http.config_file) }}
        - source: salt://monitor/datadog/files/hbase_regionserver_http.yaml.jinja
        - user: {{ datadog.config.user }}
        - group: {{ datadog.config.group }}
        - mode: {{ file_permission_mode }}
        - template: jinja
        - defaults:
            hostname: {{ hostname }}.{{ domain }}
            service_name: {{ datadog_metrics_settings.hbase_regionserver_http.service_name }}
            hbase_regionserver_http_port: {{ datadog_metrics_settings.hbase_regionserver_http.port }}

check_package_file_regionserver:
  file.managed:
    - name: '{{ datadog_extra_pkg_dir }}/{{ check_hbase_regionserver_file }}'
    - source: https://{{artifactory_user}}:{{artifactory_pswd}}@{{check_hbase_regionserver_path }}
    - user: root
    - group: root
    - mode: 644
    - hash_type: sha256
    - source_hash: {{ check_hbase_regionserver_checksum }}
    - replace: true
    - unless: 'sha256sum -c <<< "{{ check_hbase_regionserver_checksum }} {{ datadog_extra_pkg_dir }}/{{ check_hbase_regionserver_file }}"'

remove_pkg_regionserver:
  cmd.run:
    - name: {{ pip_path }} uninstall --yes {{ check_hbase_regionserver_name  }}
    - require:
      - file: '{{ datadog_extra_pkg_dir }}/{{ check_hbase_regionserver_file }}'

install_pkg_regionserver:
  cmd.run:
    - name: datadog-agent integration install -w -r {{ datadog_extra_pkg_dir }}/{{ check_hbase_regionserver_file  }}
    - unless: ({{ pip_path }} show {{ datadog_extra_pkg_dir }}/{{ check_hbase_regionserver_name |replace("_", "-") }} | grep Version | grep -q {{ check_hbase_regionserver_version }}
    - require:
      - file: '{{ datadog_extra_pkg_dir }}/{{ check_hbase_regionserver_file }}'

pkg_file_chown_regionserver:
    file.directory:
        - name: /opt/datadog-agent/embedded/lib/python3.8/site-packages/datadog_checks/{{ check_hbase_regionserver_name }}
        - user: {{ datadog.config.user }}
        - group: {{ datadog.config.group }}
        - recurse:
            - user
            - group

{% endif %}

{% if ( stype == 'elasticsearch' or 'elasticsearch' in stype ) %}

datadog_elastic_confd_dir:
    file.directory:
        - name: {{ datadog_metrics_settings.elastic.config_folder }}
        - user: {{ datadog.config.user }}
        - group: {{ datadog.config.group }}
        - dir_mode: 0755
        - makedirs: True
        - recurse:
            - user
            - group

datadog_elastic_confd_installed:
    file.managed:
        - name: {{ '%s/%s'|format(datadog_metrics_settings.elastic.config_folder, datadog_metrics_settings.elastic.config_file) }}
        - source: salt://monitor/datadog/files/elastic.yaml.jinja
        - user: {{ datadog.config.user }}
        - group: {{ datadog.config.group }}
        - mode: {{ file_permission_mode }}
        - template: jinja
        - defaults:
            service_name: {{ datadog_metrics_settings.elastic.service_name }}
            elastic_port: {{ datadog_metrics_settings.elastic.port }}

{% endif %}

datadog_ping_confd_dir:
    file.directory:
        - name: {{ datadog_metrics_settings.check_ping.config_folder }}
        - user: {{ datadog.config.user }}
        - group: {{ datadog.config.group }}
        - dir_mode: 0755
        - makedirs: True
        - recurse:
            - user
            - group

datadog_ping_installed:
    file.managed:
        - name: {{ '%s/%s'|format(datadog_metrics_settings.check_ping.config_folder, datadog_metrics_settings.check_ping.config_file) }}
        - source: salt://monitor/datadog/files/check_ping.yaml.jinja
        - user: {{ datadog.config.user }}
        - group: {{ datadog.config.group }}
        - mode: {{ file_permission_mode }}
        - template: jinja

check_package_file_ping:
  file.managed:
    - name: '{{ datadog_extra_pkg_dir }}/{{ check_ping_file }}'
    - source: https://{{artifactory_user}}:{{artifactory_pswd}}@{{check_ping_path}}
    - user: root
    - group: root
    - mode: 644
    - hash_type: sha256
    - source_hash: {{ check_ping_checksum }}
    - replace: true
    - unless: 'sha256sum -c <<< "{{ check_ping_checksum }} {{ datadog_extra_pkg_dir }}/{{ check_ping_file }}"'

remove_pkg_ping:
  cmd.run:
    - name: {{ pip_path }} uninstall --yes {{ check_ping_name }}
    - require:
      - file: {{ datadog_extra_pkg_dir }}/{{ check_ping_file }}

# install ping package and workaround bug install missing dir regarding ping v1.0.2
install_pkg_ping:
  cmd.run:
    - name: 'mkdir -p /opt/datadog-agent/embedded/lib/python3.8/site-packages/datadog_checks/ping/data && datadog-agent integration install -w -r {{ datadog_extra_pkg_dir }}/{{ check_ping_file }}'
    - unless: ({{ pip_path }} show {{ check_ping_name|replace("_", "-") }} | grep Version | grep -q {{ check_ping_version }}
    - require:
      - file: {{ datadog_extra_pkg_dir }}/{{ check_ping_file }}

pkg_file_chown_ping:
    file.directory:
        - name: /opt/datadog-agent/embedded/lib/python3.8/site-packages/datadog_checks/{{check_ping_name}}
        - user: {{ datadog.config.user }}
        - group: {{ datadog.config.group }}
        - recurse:
            - user
            - group

#=========================================================
#   Configuring systemd
#=========================================================
datadog_agent_service:
    service.running:
        - name: datadog-agent
        - enable: True

{% endif %}
