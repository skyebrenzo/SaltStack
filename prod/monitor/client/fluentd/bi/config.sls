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
    pubsub_bi_topic,
    pod_id
    with context
%}

{%
  from 'common/env_vars.sls' import
  pod_id,
  cloud_provider
  with context
%}

{% if cloud_provider == 'aws' -%}
google_fluentd_bi_config:
  file.managed:
    - template: jinja
    - name: /etc/google-fluentd/config.d/bi_pipeline.conf
    - source: salt://monitor/client/fluentd/bi/config/bi_pipeline_aws.conf.jinja
    - makedirs: True
    - user: {{ user }}
    - group: {{ group }}
    - mode: 640
    - replace : True
    - defaults:
        pod_name: {{ pod_name }}
        performance_analytics_project_id: {{ performance_analytics_project_id }}
        pubsub_bi_topic: {{ pubsub_bi_topic }}
        pod_id: {{ pod_id }}
{% endif -%}

{% if cloud_provider == 'gce' -%}
google_fluentd_bi_config:
  file.managed:
    - template: jinja
    - name: /etc/google-fluentd/config.d/bi_pipeline.conf
    - source: salt://monitor/client/fluentd/bi/config/bi_pipeline_gce.conf.jinja
    - makedirs: True
    - user: {{ user }}
    - group: {{ group }}
    - mode: 640
    - replace : True
    - defaults:
        pod_name: {{ pod_name }}
        performance_analytics_project_id: {{ performance_analytics_project_id }}
        pubsub_bi_topic: {{ pubsub_bi_topic }}
        pod_id: {{ pod_id }}
{% endif -%}


{% endif -%}
