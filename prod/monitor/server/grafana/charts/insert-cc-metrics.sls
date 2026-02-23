{% from 'common/env_vars.sls' import env,hostname,pod_config,grafana_token -%}
{% from 'monitor/client/telegraf/templates/inc.sls' import grafana_host, grafana_username, grafana_password, grafana_protocol -%}

{% if env == 'dev' or env == 'qa' %}
{% set header = '-H "Accept: application/json" -H "Content-Type: application/json" -H "Authorization:Bearer ' + grafana_token + '"' -%}
{% else %}
{% set header = '-H "Accept: application/json" -H "Content-Type: application/json" -H "Authorization:Basic ' + grafana_token + '"' -%}
{% endif %}

{% set grafana_url = "%s://%s/api/dashboards/import" % (grafana_protocol, grafana_host)-%}
{% set grafana_url2 = "%s://%s/api/dashboards/db" % (grafana_protocol, grafana_host)-%}
{% set grafana_datasource_url = "%s://%s/api/datasources" % (grafana_protocol, grafana_host)-%}

{# For backed up json files #}
{% set template_json = ["content-export"] -%}
{% for json in template_json %}
delete_json_{{ json }}:
  file.absent:
    - name: /etc/telegraf/telegraf.d/charts/grafana-{{ json }}-template.json

/etc/telegraf/telegraf.d/charts/grafana-{{ json }}-template.json:
  file.managed:
    - source: salt://monitor/server/grafana/charts/templates/template-json/grafana-{{ json }}-template.jinja
    - user: root
    - group: root
    - dir_mode: 0644
    - file_mode: 0644
    - template: jinja
  cmd.run:
     - names:
       - 'curl {{ header }} -X DELETE {{ grafana_url2 }}/{{ json }}-metrics'
       - 'curl {{ header }} -X POST --data @/etc/telegraf/telegraf.d/charts/grafana-{{json}}-template.json {{ grafana_url2 }}'
{% endfor %}
