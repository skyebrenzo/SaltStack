{% from 'common/env_vars.sls' import pod_defaults, hostname,domain,pod_config %}
{% from 'monitor/datadog/inc.sls' import env,repo_base_url,pillar_default_file,api_key_gcp,app_salt_key_gcp,datadog_script,message,jira,pod_name,duration,datadog_enable,minion %}

{% if datadog_enable != False %}
  {% set end= salt['cmd.shell']('date -d \'5 minute\' "+%s"  ') %}
  {% set message = salt['pillar.get']('silence_reason', "Silenced by salt") %}

datadog_downtime_minion_5m:
    cmd.run:
      - name: >-
          /usr/bin/curl -X POST "https://api.us5.datadoghq.com/api/v1/downtime" -H  "Content-Type: application/json" -H "DD-API-KEY: {{ api_key_gcp }}" -H "DD-APPLICATION-KEY: {{ app_salt_key_gcp }}" -d '{ "end": "{{ end }}", "message": "{{ message }}", "scope": [ "host:{{ hostname }}.{{ domain }}" ]}'

{% endif %}

