{% from 'monitor/client/fluentd/common/common_vars.jinja' import pod_name, user, group, stype -%}

{% if stype == 'tomcat' or 'tomcat' in stype %}
{#
google_fluentd_infuxdb_symevents_config:
  file.managed:
    - template: jinja
    - name: /etc/google-fluentd/config.d/sym-events.conf
    - source: salt://monitor/client/fluentd/metrics/influxdb/config/sym-events.jinja
    - makedirs: True
    - user: {{ user }}
    - group: {{ group }}
    - mode: 640
    - replace : True
    - defaults:
        pod_name: {{ pod_name }}
#}

google_fluentd_infuxdb_symlogs_config:
  file.managed:
    - template: jinja
    - name: /etc/google-fluentd/config.d/sym-logs.conf
    - source: salt://monitor/client/fluentd/metrics/influxdb/config/sym-logs.jinja
    - makedirs: True
    - user: {{ user }}
    - group: {{ group }}
    - mode: 640
    - replace : True
    - defaults:
        pod_name: {{ pod_name }}

/opt/google-fluentd/embedded/lib/ruby/gems/2.1.0/gems/fluent-plugin-json-transform-0.0.2/lib/transform:
  file:
    - recurse
    - source: salt://monitor/client/fluentd/metrics/influxdb/utils
    - user: root
    - group: root
    - dir_mode: 0755
    - file_mode: 0755

{% endif %}