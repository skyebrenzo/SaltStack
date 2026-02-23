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
    pubsub_msg_trace_topic,
    sbe_version
    with context
%}

{% from 'common/env_vars.sls' import cloud_provider with context %}

{% if cloud_provider == 'aws' -%}
google_fluentd_msg_trace_config:
  file.managed:
    - template: jinja
    - name: /etc/google-fluentd/config.d/msg-trace.conf
    - source: salt://monitor/client/fluentd/msg-trace/config/msg_trace_aws.conf.jinja
    - makedirs: True
    - user: {{ user }}
    - group: {{ group }}
    - mode: 640
    - replace : True
    - defaults:
        pod_name: {{ pod_name }}
        performance_analytics_project_id: {{ performance_analytics_project_id }}
        pubsub_msg_trace_topic: {{ pubsub_msg_trace_topic }}
        sbe_version: {{ sbe_version }}
{% endif -%}

{% if cloud_provider == 'gce' -%}
google_fluentd_msg-trace_config:
  file.managed:
    - template: jinja
    - name: /etc/google-fluentd/config.d/msg-trace.conf
    - source: salt://monitor/client/fluentd/msg-trace/config/msg_trace_gce.conf.jinja
    - makedirs: True
    - user: {{ user }}
    - group: {{ group }}
    - mode: 640
    - replace : True
    - defaults:
        pod_name: {{ pod_name }}
        performance_analytics_project_id: {{ performance_analytics_project_id }}
        pubsub_msg_trace_topic: {{ pubsub_msg_trace_topic }}
        sbe_version: {{ sbe_version }}
{% endif -%}


{% endif -%}
