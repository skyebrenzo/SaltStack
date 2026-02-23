{% from 'common/env_vars.sls' import pod_defaults, hostname,domain,pod_config %}
{% from 'monitor/datadog/inc.sls' import env,repo_base_url,pillar_default_file,api_key_gcp,app_salt_key_gcp,datadog_script,message,jira,pod_name,duration,datadog_enable,minion %}

{% if datadog_enable != False %}
datadog_downtime_minion_cancel:
  cmd.run:
    - name: >-
        /usr/bin/curl -X POST "https://api.us5.datadoghq.com/api/v1/downtime/cancel/by_scope" -H  "Content-Type: application/json" -H "DD-API-KEY: {{ api_key_gcp }}" -H "DD-APPLICATION-KEY: {{ app_salt_key_gcp }}" -d    '{ "scope": "host:{{ hostname }}.{{ domain }}" }'

{% endif %}

