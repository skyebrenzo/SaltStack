#----------------------------------------------------------------------------
# Import Stackdriver Account Configs
#----------------------------------------------------------------------------

{%
  from 'monitor/client/fluentd/common/common_vars.jinja' import
    stype,
    with context
%}

{% if stype == 'nginx' or 'nginx' in stype or stype == 'tomcat' or 'tomcat' in stype or stype == 'ensrapi' or 'ensrapi' in stype or stype == 'ensds' or 'ensds' in stype %}

{%
  from 'monitor/client/fluentd/common/common_vars.jinja' import
    pod_name,
    user,
    group,
    performance_analytics_project_id,
    pubsub_topic,
    cloud_log_version,
    nginx_version,
    directory_version,
    tomcat_version,
    sbe_version
    with context
%}

{% from 'common/env_vars.sls' import cloud_provider with context %}

{% if cloud_provider == 'aws' -%}
google_fluentd_docker_config:
  file.managed:
    - template: jinja
    - name: /etc/google-fluentd/config.d/analytics.conf
    - source: salt://monitor/client/fluentd/metrics/pubsub/config/analytics_aws.conf.jinja
    - makedirs: True
    - user: {{ user }}
    - group: {{ group }}
    - mode: 640
    - replace : True
    - defaults:
        pod_name: {{ pod_name }}
        performance_analytics_project_id: {{ performance_analytics_project_id }}
        pubsub_topic: {{ pubsub_topic }}
        cloud_log_version: {{ cloud_log_version or "null" }}
        nginx_version: {{ nginx_version or "null" }}
        directory_version: {{ directory_version or "null" }}
        tomcat_version: {{ tomcat_version or "null" }}
        sbe_version: {{ sbe_version or "null" }}
{% endif -%}

{% if cloud_provider == 'gce' -%}
google_fluentd_docker_config:
  file.managed:
    - template: jinja
    - name: /etc/google-fluentd/config.d/analytics.conf
    - source: salt://monitor/client/fluentd/metrics/pubsub/config/analytics_gce.conf.jinja
    - makedirs: True
    - user: {{ user }}
    - group: {{ group }}
    - mode: 640
    - replace : True
    - defaults:
        pod_name: {{ pod_name }}
        performance_analytics_project_id: {{ performance_analytics_project_id }}
        pubsub_topic: {{ pubsub_topic }}
        cloud_log_version: {{ cloud_log_version or "null" }}
        nginx_version: {{ nginx_version or "null" }}
        directory_version: {{ directory_version or "null" }}
        tomcat_version: {{ tomcat_version or "null" }}
        sbe_version: {{ sbe_version or "null" }}
{% endif -%}

{% endif -%}
