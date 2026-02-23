{% from 'common/env_vars.sls' import stype, hostname -%}
{% if stype == 'influxdb' or 'influxdb' in stype -%}
{% set dlp_alerts = ["dlp_api_service_violations","dlp_event_listener_error_rate","dlp_event_listener_violations","dlp_symproxy_error_rate"] -%}

{% for check in dlp_alerts -%}

/etc/kapacitor/config.d/{{ check }}.tick:
  file.managed:
    - source: salt://monitor/server/kapacitor/templates/checks/{{check}}.jinja
    - makedirs: True
    - user: root
    - group: root
    - mode: 0644
    - template: jinja

enable_kapacitor_{{check}}:
  kapacitor.task_present:
    - name: {{check}}
    - tick_script: /etc/kapacitor/config.d/{{check}}.tick
    - task_type: stream
    - database: fluentd
    - retention_policy: autogen
    - enable: true

{% endfor -%}

{% endif -%}