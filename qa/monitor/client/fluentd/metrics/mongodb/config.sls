{% from 'common/env_vars.sls' import env %}

# TODO: Move script and salt state to proper location as it should not depend on FluentD data (i.e., 'common' should be on same level of 'mongodb' and 'fluentd')

{%
  from 'monitor/client/fluentd/common/common_vars.jinja' import
    performance_analytics_project_id,
    performance_analytics_private_key_id,
    performance_analytics_private_key,
    performance_analytics_client_email,
    performance_analytics_client_id,
    performance_analytics_token_uri,
    performance_analytics_auth_uri,
    performance_analytics_auth_provider_x509_cert_url,
    performance_analytics_client_x509_cert_url
%}

# Escape the "\n" special characters in the private key
{% set performance_analytics_private_key = performance_analytics_private_key|replace('\n', '\\\\n') %}

{% set pubsub_topic = 'global-logs-' + env %}
{% set client_key_pattern = salt['pillar.get']('client_key_pattern', '.*') %}


mongo_db_metrics_dir:
  file.directory:
    - name: /data/mongo_db_metrics
    - user: root
    - group: root
    - dir_mode: 755
    - makedirs: True


mongo_db_metrics_service_account_setup:
  file.managed:
    - name: /data/mongo_db_metrics/performance_analytics_credentials.json
    - source: salt://monitor/client/fluentd/common/performance_analytics_credentials.json.jinja
    - template: jinja
    - makedirs: True
    - user: root
    - group: root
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


mongo_db_metrics_copy_collect_package:
  file.recurse:
    - name: /data/mongo_db_metrics/collect
    - source: salt://monitor/client/fluentd/metrics/mongodb/collect
    - user: root
    - group: root
    - dir_mode: 755
    - replace : True

mongo_db_metrics_copy_collect_metrics_script:
   file.managed:
    - name: /data/mongo_db_metrics/collect_metrics.sh
    - source: salt://monitor/client/fluentd/metrics/mongodb/collect_metrics.sh
    - user: root
    - group: root
    - mode: 755

mongo_db_metrics_uninstall_virtualenv:
  file.absent:
    - name: /data/mongo_db_metrics/venv-publish-mongo-db-metrics

mongo_db_metrics_install_virtualenv:
  virtualenv.managed:
    - name: /data/mongo_db_metrics/venv-publish-mongo-db-metrics
    - system_site_packages: False
    - requirements: salt://monitor/client/fluentd/metrics/mongodb/collect/requirements.txt

mongo_db_metrics_crontab:
  file.blockreplace:
    - name: /etc/crontab
    - marker_start: "# START managed zone: mongodb_metrics -DO-NOT-EDIT-"
    - marker_end: "# END managed zone: mongodb_metrics --"
    - content: |
        # Triggers script to collect pod metrics from Mongo database on salt minions
        5 4 * * * root /data/mongo_db_metrics/collect_metrics.sh users_total active_end_users_total active_service_accounts_total users_count_by_company -pp '{{ performance_analytics_project_id }}' -pt '{{ pubsub_topic }}' -ckp '{{ client_key_pattern }}'
        5 0 * * 6 root /data/mongo_db_metrics/collect_metrics.sh total_users_and_{entitlement} total_active_users_and_{entitlement} -pp '{{ performance_analytics_project_id }}' -pt '{{ pubsub_topic }}' -ckp '{{ client_key_pattern }}'
    - append_if_not_found: True
    - backup: '.bak'
    - show_changes: True
