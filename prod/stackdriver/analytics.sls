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
    pod_name,
    user,
    group,
    cloud_provider,
    performance_analytics_project_id,
    pubsub_topic
    with context
%}


{% if cloud_provider == 'aws' -%}
google_fluentd_docker_config:
  file.managed:
    - template: jinja
    - name: /data/google-fluentd/config.d/analytics.conf
    - source: salt://stackdriver/files/analytics_aws.conf.jinja
    - makedirs: True
    - user: {{ user }}
    - group: {{ group }}
    - mode: 640
    - replace : True
    - defaults:
        pod_name: {{ pod_name }}
        performance_analytics_project_id: {{ performance_analytics_project_id }}
        pubsub_topic: {{ pubsub_topic }}
{% endif -%}

{% if cloud_provider == 'gce' -%}
google_fluentd_docker_config:
  file.managed:
    - template: jinja
    - name: /data/google-fluentd/config.d/analytics.conf
    - source: salt://stackdriver/files/analytics_gce.conf.jinja
    - makedirs: True
    - user: {{ user }}
    - group: {{ group }}
    - mode: 640
    - replace : True
    - defaults:
        pod_name: {{ pod_name }}
        performance_analytics_project_id: {{ performance_analytics_project_id }}
        pubsub_topic: {{ pubsub_topic }}
{% endif -%}

google_fluentd_stop:
  service.dead:
    - name: google-fluentd

google_fluentd_restart:
  service.running:
    - name: google-fluentd

{% endif -%}
