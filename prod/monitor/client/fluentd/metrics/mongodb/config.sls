{% from 'common/env_vars.sls' import env %}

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

{% if env  == 'dev' -%}
{% set pubsub_topic = 'global-logs-dev' -%}
{% endif -%}

{% if env  == 'qa' -%}
{% set pubsub_topic = 'global-logs-qa' -%}
{% endif -%}

{% if env  == 'uat' -%}
{% set pubsub_topic = 'global-logs-uat' -%}
{% endif -%}

{% if env  == 'stage' -%}
{% set pubsub_topic = 'global-logs-stage' -%}
{% endif -%}

{% if env  == 'prod' -%}
{% set pubsub_topic = 'global-logs-prod' -%}
{% endif -%}



active_users_dir:
  file.directory:
    - name: /data/mongo_db_metrics
    - user: root
    - group: root
    - dir_mode: 755
    - makedirs: True


active_users_account_setup:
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


active_users_script_setup:
  file.managed:
    - name: /data/mongo_db_metrics/active_users.py
    - source: salt://monitor/client/fluentd/metrics/mongodb/config/active_users.py.jinja
    - template: jinja
    - makedirs: True
    - user: root
    - group: root
    - mode: 755
    - replace : True
    - defaults:
        performance_analytics_project_id: {{ performance_analytics_project_id }}
        pubsub_topic: {{ pubsub_topic }}

active_users_requirements_file:
  file.managed:
    - name: /data/mongo_db_metrics/requirements.txt
    - source: salt://monitor/client/fluentd/metrics/mongodb/config/requirements.txt

active_users_crontab:
  file.blockreplace:
    - name: /etc/crontab
    - marker_start: "# START managed zone: mongodb_metrics -DO-NOT-EDIT-"
    - marker_end: "# END managed zone: mongodb_metrics --"
    - content: |
        # Performance Analytics Script to gather pod metrics from mongoDB
        5 * * * * root cd /data/mongo_db_metrics/ && virtualenv venv-publish-mongo-db-metrics && source venv-publish-mongo-db-metrics/bin/activate && pip install setuptools pip -U && pip install -r requirements.txt -U && python active_users.py && deactivate
    - append_if_not_found: True
    - backup: '.bak'
    - show_changes: True
