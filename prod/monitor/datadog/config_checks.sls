{% from 'monitor/datadog/inc.sls' import config_folder,config_file,datadog,api_key,datadog_enable,gcp_account,datadog_metrics_settings,file_permission_mode,hz_install,datadog_checks_settings,vanity_name,hz_server,ib_host, splunk_admin_username, splunk_admin_password,artifactory_repo,artifactory_user,artifactory_pswd,install_firehose,foxpass_api_key,foxpass_api_url,foxpass_user,min_collection_interval,gce_status_enable,hz_client_only,check_vault_get_enable,check_hbase_healthcheck_enable,check_shell_misc_enable,check_shell_misc_metrics,check_rtc_cs_enable,check_rtc_meet_enable,whatsapp_status_enable %}
{% from 'common/env_vars.sls' import env,pod_short,pod_env,pod_name,cloud_provider,hostname,domain,pod_config,pod_region,stype,stype_list,public_pod  %}

{% set http_services = [] -%} # list contains all the services, append a service based on the logic.
{% set aggregate_services = [] -%}
{% set keymanager = salt['pillar.get'](pod_config + ':install_keymanager', True) -%}

{% if ( ( stype == 'tomcat' or 'tomcat' in stype )  and not hz_server) -%}
    {% do aggregate_services.append(datadog_checks_settings.sbe_aggregated) -%}

    {% for key,app in datadog_checks_settings.webapps.iteritems() -%}
        {% if app.name == 'firehose' -%}
            {% if install_firehose -%}
                {% do http_services.append(app) -%}
            {% endif -%}
        {% else -%}
            {% do http_services.append(app) -%}
        {% endif -%}
    {% endfor -%}
    {% if keymanager == True -%}

        {% do http_services.append(datadog_checks_settings.agent_aggregated) -%}
        {% do http_services.append(datadog_checks_settings.agent_v3) -%}
        {% do http_services.append(datadog_checks_settings.relay) -%}
        {% do aggregate_services.append(datadog_checks_settings.oncloud_km) -%}
        {% do aggregate_services.append(datadog_checks_settings.oncloud_km_vital_signs) -%}
    {% else %}
        {% do aggregate_services.append(datadog_checks_settings.onprem_km) -%}
    {% endif -%}
{% endif -%}

{% if ( stype == 'nginx' or 'nginx' in stype ) -%}
    #===================================
    # Enable RTC CS and RTC Meet checks
    #===================================
    {% set rtc_cs_onprem = salt['pillar.get'](pod_config + ':rtc:cs:st', false) -%}

    {% if check_rtc_cs_enable -%}
        {% if rtc_cs_onprem -%}
            {% do http_services.append(datadog_checks_settings.rtc_cs_debug_info) -%}
        {% else -%}
            {% do http_services.append(datadog_checks_settings.rtc_cs_debug_health) -%}
        {% endif -%}
    {% endif -%}

    {% if check_rtc_meet_enable and not rtc_cs_onprem -%}
        {% do http_services.append(datadog_checks_settings.rtc_meet_health) -%}
    {% endif -%}

    #===================================
    # Enable BFF check
    #===================================
    {% do http_services.append(datadog_checks_settings.bff_health) -%}
    {% do http_services.append(datadog_checks_settings.bff_pod_health) -%}
{% endif -%}

{% if ( stype == 'salt-master' or 'salt-master' in stype ) -%}
    #===================================
    # Enable RTC CS MT and RTC Meet checks ('stage' exists only in us-east-1)
    #===================================
    {% do http_services.append(datadog_checks_settings.rtc_cs_debug_info_mt_us_east_1) -%}
    {% do http_services.append(datadog_checks_settings.rtc_meet_debug_info_mt_us_east_1) -%}
    {% if env != 'stage' -%}
        {% do http_services.append(datadog_checks_settings.rtc_cs_debug_info_mt_eu_west_1) -%}
        {% do http_services.append(datadog_checks_settings.rtc_cs_debug_info_mt_ap_southeast_1) -%}
        {% do http_services.append(datadog_checks_settings.rtc_meet_debug_info_mt_eu_west_1) -%}
        {% do http_services.append(datadog_checks_settings.rtc_meet_debug_info_mt_ap_southeast_1) -%}
    {% endif -%}

    #===================================
    # Enable Artifactory checks
    #===================================
    {% set artifactory_check = { "name": "artifactory", "url": artifactory_repo, "username": artifactory_user, "password": artifactory_pswd, "content_match": "OK" } -%}
    {% do http_services.append(artifactory_check) -%}
    #===================================
    # Enable Connect Apps HealthCheck
    #===================================
    {% if whatsapp_status_enable ==  True -%}
      {% do http_services.append(datadog_checks_settings.connect_platform_health) -%}
    {% endif -%}
{% endif -%}

{% if ( stype == 'sftp' or 'sftp' in stype ) and  not public_pod and keymanager == True-%}
  {% do http_services.append(datadog_checks_settings.ce_service) -%}
{% endif -%}

{% if ( stype == 'solr' or 'solr' in stype ) -%}
    {% do http_services.append(datadog_checks_settings.solr_directory) -%}
    {% do http_services.append(datadog_checks_settings.solr_socialmessage) -%}
    {% do http_services.append(datadog_checks_settings.solr_room) -%}
    {% do http_services.append(datadog_checks_settings.solr_cors) -%}
{# #}
{% endif -%}

{% if cloud_provider == 'gce' -%}
    {% set mtu = 1460 -%}
{% else -%}
    {% set mtu = 1500 -%}
{% endif -%}

{% if ( stype == 'powerdns' or 'powerdns' in stype ) %}
    #============================================
    # Powerdns checks
    #============================================
    {% do http_services.append(datadog_checks_settings.check_pdns_sync) %}
{% endif -%}

{% if ib_host %}
    #======================================================
    #  Integration bridge checks
    #======================================================
    {% do http_services.append(datadog_checks_settings.check_integration) %}
{% endif -%}

{% if ( stype == 'logstash' or 'logstash' in stype ) %}
    #============================================
    #  Adding Splunk Checks
    #============================================
    # Populate the pre-defined dict `check_splunk_health` with sensitive data
    {% do datadog_checks_settings.check_splunk_health.update({ "username": splunk_admin_username, "password": splunk_admin_password }) -%}
    {% do http_services.append(datadog_checks_settings.check_splunk_health) %}

    #============================================
    # Logstash pipeline checks
    #============================================
datadog_logstash_pipeline_check:
    file.managed:
        - name: {{ datadog_checks_settings.logstash_pipeline_check.script_location }}
        - source: salt://monitor/datadog/files/checks/check_logstash_pipelines.py
        - user: {{ datadog.config.user }}
        - group: {{ datadog.config.group }}
        - mode: {{ file_permission_mode }}

datadog_logstash_pipeline_confd_dir:
    file.directory:
        - name: {{ datadog_checks_settings.logstash_pipeline_check.config_folder }}
        - user: {{ datadog.config.user }}
        - group: {{ datadog.config.group }}
        - dir_mode: 0755
        - makedirs: True
        - recurse:
            - user
            - group

datadog_logstash_pipeline_installed:
    file.managed:
        - name: {{ '%s/%s'|format(datadog_checks_settings.logstash_pipeline_check.config_folder, datadog_checks_settings.logstash_pipeline_check.config_file) }}
        - source: salt://monitor/datadog/files/check_logstash_pipeline.yaml.jinja
        - user: {{ datadog.config.user }}
        - group: {{ datadog.config.group }}
        - mode: {{ file_permission_mode }}
        - template: jinja
{% endif -%}

{% if http_services|length > 0 %}
datadog_http_confd_installed:
    file.managed:
        - name: {{ '%s/%s'|format(datadog_checks_settings.http_install_settings.config_folder, datadog_checks_settings.http_install_settings.config_file) }}
        - source: salt://monitor/datadog/files/http_check.yaml.jinja
        - user: {{ datadog.config.user }}
        - group: {{ datadog.config.group }}
        - mode: {{ file_permission_mode }}
        - template: jinja
        - defaults:
            http_checks: {{ http_services }}
            domain: {{ domain }}
            hostname: {{ hostname }}
            vanity_name: {{ vanity_name }}
            env: {{ env }}
{% endif -%}

{% if aggregate_services|length > 0 %}

datadog_aggregated_check:
    file.managed:
        - name: {{ datadog_checks_settings.aggregate_check_install_settings.script_location }}
        - source: salt://monitor/datadog/files/checks/sbe_aggregate_check.py
        - user: {{ datadog.config.user }}
        - group: {{ datadog.config.group }}
        - mode: {{ file_permission_mode }}

datadog_aggregated_confd_dir:
    file.directory:
        - name: {{ datadog_checks_settings.aggregate_check_install_settings.config_folder }}
        - user: {{ datadog.config.user }}
        - group: {{ datadog.config.group }}
        - dir_mode: 0755
        - makedirs: True
        - recurse:
            - user
            - group

datadog_aggregated_confd_installed:
    file.managed:
        - name: {{ '%s/%s'|format(datadog_checks_settings.aggregate_check_install_settings.config_folder, datadog_checks_settings.aggregate_check_install_settings.config_file) }}
        - source: salt://monitor/datadog/files/sbe_aggregate_check.yaml.jinja
        - user: {{ datadog.config.user }}
        - group: {{ datadog.config.group }}
        - mode: {{ file_permission_mode }}
        - template: jinja
        - defaults:
            aggregate_checks: {{ aggregate_services }}
            domain: {{ domain }}
            hostname: {{ hostname }}
{% endif -%}

datadog_mtu_check:
    file.managed:
        - name: {{ datadog_checks_settings.check_mtu.script_location }}
        - source: salt://monitor/datadog/files/checks/check_mtu.py
        - user: {{ datadog.config.user }}
        - group: {{ datadog.config.group }}
        - mode: {{ file_permission_mode }}

datadog_mtu_check_confd_dir:
    file.directory:
        - name: {{ datadog_checks_settings.check_mtu.config_folder }}
        - user: {{ datadog.config.user }}
        - group: {{ datadog.config.group }}
        - dir_mode: 0755
        - makedirs: True
        - recurse:
            - user
            - group

datadog_mtu_check_confd_installed:
    file.managed:
        - name: {{ '%s/%s'|format(datadog_checks_settings.check_mtu.config_folder, datadog_checks_settings.check_mtu.config_file) }}
        - source: salt://monitor/datadog/files/check_mtu.yaml.jinja
        - user: {{ datadog.config.user }}
        - group: {{ datadog.config.group }}
        - mode: {{ file_permission_mode }}
        - template: jinja
        - defaults:
            service_name: {{ datadog_checks_settings.check_mtu.service }}
            mtu: {{ mtu }}

datadog_dmesg_check:
    file.managed:
        - name: {{ datadog_checks_settings.check_dmesg.script_location }}
        - source: salt://monitor/datadog/files/checks/check_dmesg.py
        - user: {{ datadog.config.user }}
        - group: {{ datadog.config.group }}
        - mode: {{ file_permission_mode }}

datadog_dmesg_check_confd_dir:
    file.directory:
        - name: {{ datadog_checks_settings.check_dmesg.config_folder }}
        - user: {{ datadog.config.user }}
        - group: {{ datadog.config.group }}
        - dir_mode: 0755
        - makedirs: True
        - recurse:
            - user
            - group

datadog_dmesg_check_confd_installed:
    file.managed:
        - name: {{ '%s/%s'|format(datadog_checks_settings.check_dmesg.config_folder, datadog_checks_settings.check_dmesg.config_file) }}
        - source: salt://monitor/datadog/files/check_dmesg.yaml.jinja
        - user: {{ datadog.config.user }}
        - group: {{ datadog.config.group }}
        - mode: {{ file_permission_mode }}
        - template: jinja
        - defaults:
            service_name: {{ datadog_checks_settings.check_dmesg.service }}

datadog_ping_check_confd_dir:
    file.directory:
        - name: {{ datadog_checks_settings.check_ping.config_folder }}
        - user: {{ datadog.config.user }}
        - group: {{ datadog.config.group }}
        - dir_mode: 0755
        - makedirs: True
        - recurse:
            - user
            - group

datadog_ping_check_confd_installed:
    file.managed:
        - name: {{ '%s/%s'|format(datadog_checks_settings.check_ping.config_folder, datadog_checks_settings.check_ping.config_file) }}
        - source: salt://monitor/datadog/files/check_ping.yaml.jinja
        - user: {{ datadog.config.user }}
        - group: {{ datadog.config.group }}
        - mode: {{ file_permission_mode }}
        - template: jinja

{% if ( ( stype == 'tomcat' or 'tomcat' in stype )  and not hz_server) -%}

datadog_deadlock_check:
    file.managed:
        - name: {{ datadog_checks_settings.tomcat_deadlock_settings.script_location }}
        - source: salt://monitor/datadog/files/checks/check_deadlock.py
        - user: {{ datadog.config.user }}
        - group: {{ datadog.config.group }}
        - mode: {{ file_permission_mode }}

datadog_deadlock_confd_dir:
    file.directory:
        - name: {{ datadog_checks_settings.tomcat_deadlock_settings.config_folder }}
        - user: {{ datadog.config.user }}
        - group: {{ datadog.config.group }}
        - dir_mode: 0755
        - makedirs: True
        - recurse:
            - user
            - group

datadog_deadlock_confd_installed:
    file.managed:
        - name: {{ '%s/%s'|format(datadog_checks_settings.tomcat_deadlock_settings.config_folder, datadog_checks_settings.tomcat_deadlock_settings.config_file) }}
        - source: salt://monitor/datadog/files/tomcat_deadlock_config.yaml.jinja
        - user: {{ datadog.config.user }}
        - group: {{ datadog.config.group }}
        - mode: {{ file_permission_mode }}
        - template: jinja
        - defaults:
            service_name: {{ datadog_checks_settings.tomcat_deadlock_settings.service }}

{% endif %}

#===============================================================
#  Thread count check
#================================================================

datadog_thread_count_check:
    file.managed:
        - name: {{ datadog_checks_settings.check_thread_count.script_location }}
        - source: salt://monitor/datadog/files/checks/check_thread_count.py
        - user: {{ datadog.config.user }}
        - group: {{ datadog.config.group }}
        - mode: {{ file_permission_mode }}

datadog_thread_count_check_confd_dir:
    file.directory:
        - name: {{ datadog_checks_settings.check_thread_count.config_folder }}
        - user: {{ datadog.config.user }}
        - group: {{ datadog.config.group }}
        - dir_mode: 0755
        - makedirs: True
        - recurse:
            - user
            - group

datadog_thread_count_check_confd_installed:
    file.managed:
        - name: {{ '%s/%s'|format(datadog_checks_settings.check_thread_count.config_folder, datadog_checks_settings.check_thread_count.config_file) }}
        - source: salt://monitor/datadog/files/check_thread_count.yaml.jinja
        - user: {{ datadog.config.user }}
        - group: {{ datadog.config.group }}
        - mode: {{ file_permission_mode }}
        - template: jinja
        - defaults:
            service_name: {{ datadog_checks_settings.check_thread_count.service }}
            thread_count_warning: {{ datadog_checks_settings.check_thread_count.tc_critical }}
            thread_count_critical: {{ datadog_checks_settings.check_thread_count.tc_warning }}

#===============================================================
#  Foxpass client LDAP check
#================================================================
datadog_check_foxpass_client_ldap:
    file.managed:
        - name: {{ datadog_checks_settings.check_foxpass_client_ldap.script_location }}
        - source: salt://monitor/datadog/files/checks/check_foxpass_client_ldap.py
        - user: {{ datadog.config.user }}
        - group: {{ datadog.config.group }}
        - mode: {{ file_permission_mode }}

datadog_check_foxpass_client_ldap_confd_dir:
    file.directory:
        - name: {{ datadog_checks_settings.check_foxpass_client_ldap.config_folder }}
        - user: {{ datadog.config.user }}
        - group: {{ datadog.config.group }}
        - dir_mode: 0755
        - makedirs: True
        - recurse:
            - user
            - group

datadog_check_foxpass_client_ldap_confd_installed:
    file.managed:
        - name: {{ '%s/%s'|format(datadog_checks_settings.check_foxpass_client_ldap.config_folder, datadog_checks_settings.check_foxpass_client_ldap.config_file) }}
        - source: salt://monitor/datadog/files/check_foxpass_client_ldap.yaml.jinja
        - user: {{ datadog.config.user }}
        - group: {{ datadog.config.group }}
        - mode: {{ file_permission_mode }}
        - template: jinja
        - defaults:
           service_name: {{ datadog_checks_settings.check_foxpass_client_ldap.service }}
           cloud_provider: {{ cloud_provider }}

#===============================================================
#  Foxpass client public key check
#================================================================
datadog_check_foxpass_client_public_key:
    file.managed:
        - name: {{ datadog_checks_settings.check_foxpass_client_public_key.script_location }}
        - source: salt://monitor/datadog/files/checks/check_foxpass_client_public_key.py
        - user: {{ datadog.config.user }}
        - group: {{ datadog.config.group }}
        - mode: {{ file_permission_mode }}

datadog_check_foxpass_client_public_key_confd_dir:
    file.directory:
        - name: {{ datadog_checks_settings.check_foxpass_client_public_key.config_folder }}
        - user: {{ datadog.config.user }}
        - group: {{ datadog.config.group }}
        - dir_mode: 0755
        - makedirs: True
        - recurse:
            - user
            - group

datadog_check_foxpass_client_public_key_confd_installed:
    file.managed:
        - name: {{ '%s/%s'|format(datadog_checks_settings.check_foxpass_client_public_key.config_folder, datadog_checks_settings.check_foxpass_client_public_key.config_file) }}
        - source: salt://monitor/datadog/files/check_foxpass_client_public_key.yaml.jinja
        - user: {{ datadog.config.user }}
        - group: {{ datadog.config.group }}
        - mode: {{ file_permission_mode }}
        - template: jinja
        - defaults:
            service_name: {{ datadog_checks_settings.check_foxpass_client_public_key.service }}
            cloud_provider: {{ cloud_provider }}
            foxpass_api_key: {{ foxpass_api_key }}
            foxpass_api_url: {{ foxpass_api_url }}
            foxpass_user: {{ foxpass_user }}

{% if ( gce_status_enable ) -%}

datadog_check_gce_status:
    file.managed:
        - name: {{ datadog_checks_settings.check_gce_status.script_location }}
        - source: salt://monitor/datadog/files/checks/check_gce_status.py
        - user: {{ datadog.config.user }}
        - group: {{ datadog.config.group }}
        - mode: {{ file_permission_mode }}

datadog_check_gce_status_confd_dir:
    file.directory:
        - name: {{ datadog_checks_settings.check_gce_status.config_folder }}
        - user: {{ datadog.config.user }}
        - group: {{ datadog.config.group }}
        - dir_mode: 0755
        - makedirs: True
        - recurse:
            - user
            - group

datadog_check_gce_status_confd_installed:
    file.managed:
        - name: {{ '%s/%s'|format(datadog_checks_settings.check_gce_status.config_folder, datadog_checks_settings.check_gce_status.config_file) }}
        - source: salt://monitor/datadog/files/check_gce_status.yaml.jinja
        - user: {{ datadog.config.user }}
        - group: {{ datadog.config.group }}
        - mode: {{ file_permission_mode }}
        - template: jinja
        - defaults:
            service_name: {{ datadog_checks_settings.check_gce_status.service }}
{% endif %}

{% if ( check_vault_get_enable ) %}
datadog_check_shell_vault:
    file.managed:
        - name: {{ datadog_checks_settings.check_shell_vault_get.script_location }}
        - source: salt://monitor/datadog/files/checks/check_shell.py
        - user: {{ datadog.config.user }}
        - group: {{ datadog.config.group }}
        - mode: {{ file_permission_mode }}

datadog_check_shell_vault_dir:
    file.directory:
        - name: {{ datadog_checks_settings.check_shell_vault_get.config_folder }}
        - user: {{ datadog.config.user }}
        - group: {{ datadog.config.group }}
        - dir_mode: 0755
        - makedirs: True
        - recurse:
            - user
            - group

datadog_check_shell_vault_conf:
    file.managed:
        - name: {{ '%s/%s'|format(datadog_checks_settings.check_shell_vault_get.config_folder, datadog_checks_settings.check_shell_vault_get.config_file) }}
        - source: salt://monitor/datadog/files/check_vault_get.yaml.jinja
        - user: {{ datadog.config.user }}
        - group: {{ datadog.config.group }}
        - mode: {{ file_permission_mode }}
        - template: jinja
        - defaults:
            service_name: {{ datadog_checks_settings.check_shell_vault_get.service }}
{% endif %}

{% if ( check_hbase_healthcheck_enable ) %}
datadog_check_hdfs_fsck_cron__script_setup:
    file.managed:
        - name: {{ datadog_checks_settings.check_shell_hbase_healthcheck.fsck_hbck_bash_script_location  }}
        - source: salt://monitor/datadog/files/checks/crontab_hdfs_fsck_hbase_hbck.sh
        - user: {{ datadog.config.user }}
        - group: {{ datadog.config.group }}
        - mode: 740

datadog_check_hbase_hbck_crontab:
    file.blockreplace:
        - name: /etc/crontab
        - marker_start: "# START managed zone: hbase healthcheck -DO-NOT-EDIT-"
        - marker_end: "# END managed zone: hbase healthcheck --"
        - content: |
            # check every hour
            10 * * * * root {{ datadog_checks_settings.check_shell_hbase_healthcheck.fsck_hbck_bash_script_location }} hbase > /tmp/hbase_hbck_testing.log 2>&1
            20 * * * * root {{ datadog_checks_settings.check_shell_hbase_healthcheck.fsck_hbck_bash_script_location }} hdfs > /tmp/hdfs_fsck_testing.log 2>&1
        - append_if_not_found: True
        - backup: '.bak'
        - show_changes: True

datadog_check_shell_hbase:
    file.managed:
        - name: {{ datadog_checks_settings.check_shell_hbase_healthcheck.script_location }}
        - source: salt://monitor/datadog/files/checks/check_shell.py
        - user: {{ datadog.config.user }}
        - group: {{ datadog.config.group }}
        - mode: {{ file_permission_mode }}

datadog_check_shell_hbase_healthcheck_dir:
    file.directory:
        - name: {{ datadog_checks_settings.check_shell_hbase_healthcheck.config_folder }}
        - user: {{ datadog.config.user }}
        - group: {{ datadog.config.group }}
        - dir_mode: 0755
        - makedirs: True
        - recurse:
            - user
            - group

datadog_check_shell_hbase_conf:
    file.managed:
        - name: {{ '%s/%s'|format(datadog_checks_settings.check_shell_hbase_healthcheck.config_folder, datadog_checks_settings.check_shell_hbase_healthcheck.config_file) }}
        - source: salt://monitor/datadog/files/check_hdfs_hbase_healthcheck.yaml.jinja
        - user: {{ datadog.config.user }}
        - group: {{ datadog.config.group }}
        - mode: {{ file_permission_mode }}
        - template: jinja
        - defaults:
            service_name: {{ datadog_checks_settings.check_shell_hbase_healthcheck.service }}
{% endif %}

{# {% if ( check_shell_misc_enable ) -%}
datadog_check_shell_misc:
    file.managed:
        - name: {{ datadog_checks_settings.check_shell_misc.script_location }}
        - source: salt://monitor/datadog/files/checks/check_shell.py
        - user: {{ datadog.config.user }}
        - group: {{ datadog.config.group }}
        - mode: {{ file_permission_mode }}

datadog_check_shell_misc_dir:
    file.directory:
        - name: {{ datadog_checks_settings.check_shell_misc.config_folder }}
        - user: {{ datadog.config.user }}
        - group: {{ datadog.config.group }}
        - dir_mode: 0755
        - makedirs: True
        - recurse:
            - user
            - group

datadog_check_shell_misc_conf:
    file.managed:
        - name: {{ '%s/%s'|format(datadog_checks_settings.check_shell_misc.config_folder, datadog_checks_settings.check_shell_misc.config_file) }}
        - source: salt://monitor/datadog/files/check_shell_misc.yaml.jinja
        - user: {{ datadog.config.user }}
        - group: {{ datadog.config.group }}
        - mode: {{ file_permission_mode }}
        - template: jinja
        - defaults:
            service_name: {{ datadog_checks_settings.check_shell_misc.service }}
{% endif %} #}

{% if ( ( stype == 'tomcat' or 'tomcat' in stype )  and not hz_server) -%}
datadog_nginx_tomcat_certs_check:
    file.managed:
        - name: {{ datadog_checks_settings.nginx_tomcat_certs_check.script_location }}
        - source: salt://monitor/datadog/files/checks/nginx_tomcat_certs_check.py
        - user: {{ datadog.config.user }}
        - group: {{ datadog.config.group }}
        - mode: {{ file_permission_mode }}

datadog_nginx_tomcat_certs_dir:
    file.directory:
        - name: {{ datadog_checks_settings.nginx_tomcat_certs_check.config_folder }}
        - user: {{ datadog.config.user }}
        - group: {{ datadog.config.group }}
        - dir_mode: 0755
        - makedirs: True
        - recurse:
            - user
            - group

datadog_nginx_tomcat_certs_installed:
    file.managed:
        - name: {{ '%s/%s'|format(datadog_checks_settings.nginx_tomcat_certs_check.config_folder, datadog_checks_settings.nginx_tomcat_certs_check.config_file) }}
        - source: salt://monitor/datadog/files/nginx_tomcat_certs_check.jinja
        - user: {{ datadog.config.user }}
        - group: {{ datadog.config.group }}
        - mode: {{ file_permission_mode }}
        - template: jinja


{% endif %}

{% if (cloud_provider == 'gce') and ( ( stype == 'tomcat' or 'tomcat' in stype )  and not hz_server) -%}

datadog_external_certs_check:
    file.managed:
        - name: {{ datadog_checks_settings.external_certs_check.script_location }}
        - source: salt://monitor/datadog/files/checks/external_certs_check.py
        - user: {{ datadog.config.user }}
        - group: {{ datadog.config.group }}
        - mode: {{ file_permission_mode }}

datadog_external_certs_dir:
    file.directory:
        - name: {{ datadog_checks_settings.external_certs_check.config_folder }}
        - user: {{ datadog.config.user }}
        - group: {{ datadog.config.group }}
        - dir_mode: 0755
        - makedirs: True
        - recurse:
            - user
            - group

datadog_external_certs_installed:
    file.managed:
        - name: {{ '%s/%s'|format(datadog_checks_settings.external_certs_check.config_folder, datadog_checks_settings.external_certs_check.config_file) }}
        - source: salt://monitor/datadog/files/external_certs_check.yaml.jinja
        - user: {{ datadog.config.user }}
        - group: {{ datadog.config.group }}
        - mode: {{ file_permission_mode }}
        - template: jinja

{% endif -%}

{% if hz_client_only and hz_server %}

datadog_hazelcast_certs_check:
    file.managed:
        - name: {{ datadog_checks_settings.hazelcast_certs_check.script_location }}
        - source: salt://monitor/datadog/files/checks/hazelcast_certs_check.py
        - user: {{ datadog.config.user }}
        - group: {{ datadog.config.group }}
        - mode: {{ file_permission_mode }}

datadog_hazelcast_certs_dir:
    file.directory:
        - name: {{ datadog_checks_settings.hazelcast_certs_check.config_folder }}
        - user: {{ datadog.config.user }}
        - group: {{ datadog.config.group }}
        - dir_mode: 0755
        - makedirs: True
        - recurse:
            - user
            - group

datadog_hazelcast_certs_installed:
    file.managed:
        - name: {{ '%s/%s'|format(datadog_checks_settings.hazelcast_certs_check.config_folder, datadog_checks_settings.hazelcast_certs_check.config_file) }}
        - source: salt://monitor/datadog/files/hazelcast_certs_check.jinja
        - user: {{ datadog.config.user }}
        - group: {{ datadog.config.group }}
        - mode: {{ file_permission_mode }}
        - template: jinja

{% endif %}

{% if (cloud_provider == 'aws') and ( ( stype == 'salt-master' or 'salt-master' in stype ) ) and (env == 'prod') -%}

datadog_external_tools_certs_check:
    file.managed:
        - name: {{ datadog_checks_settings.external_tools_certs.script_location }}
        - source: salt://monitor/datadog/files/checks/external_tools_certs.py
        - user: {{ datadog.config.user }}
        - group: {{ datadog.config.group }}
        - mode: {{ file_permission_mode }}

datadog_external_tools_certs_dir:
    file.directory:
        - name: {{ datadog_checks_settings.external_tools_certs.config_folder }}
        - user: {{ datadog.config.user }}
        - group: {{ datadog.config.group }}
        - dir_mode: 0755
        - makedirs: True
        - recurse:
            - user
            - group

datadog_external_tools_certs_installed:
    file.managed:
        - name: {{ '%s/%s'|format(datadog_checks_settings.external_tools_certs.config_folder, datadog_checks_settings.external_tools_certs.config_file) }}
        - source: salt://monitor/datadog/files/external_tools_certs_check.yaml
        - user: {{ datadog.config.user }}
        - group: {{ datadog.config.group }}
        - mode: {{ file_permission_mode }}
        - template: jinja

datadog_legacy_external_certs_check:
    file.managed:
        - name: {{ datadog_checks_settings.legacy_external_certs_check.script_location }}
        - source: salt://monitor/datadog/files/checks/legacy_external_certs.py
        - user: {{ datadog.config.user }}
        - group: {{ datadog.config.group }}
        - mode: {{ file_permission_mode }}

datadog_legacy_external_certs_dir:
    file.directory:
        - name: {{ datadog_checks_settings.legacy_external_certs_check.config_folder }}
        - user: {{ datadog.config.user }}
        - group: {{ datadog.config.group }}
        - dir_mode: 0755
        - makedirs: True
        - recurse:
            - user
            - group

datadog_legacy_external_certs_installed:
    file.managed:
        - name: {{ '%s/%s'|format(datadog_checks_settings.legacy_external_certs_check.config_folder, datadog_checks_settings.legacy_external_certs_check.config_file) }}
        - source: salt://monitor/datadog/files/legacy_external_certs.yaml
        - user: {{ datadog.config.user }}
        - group: {{ datadog.config.group }}
        - mode: {{ file_permission_mode }}
        - template: jinja

{% endif -%}
