{% from 'common/env_vars.sls' import pod_defaults, pod_config %}
{% from 'orch/datadog/inc.sls' import env,hostname,domain,repo_base_url,pillar_default_file,api_key,app_salt_key,datadog_script,message,jira,pod_name,duration,datadog_enable,scope,monitor_tags,monitor_id,downtime_id %}

{% if datadog_enable != False %}
datadog_delete_downtime_id:
    cmd.run:
     - name: >-
         /usr/bin/curl -X DELETE https://api.us5.datadoghq.com/api/v1/downtime/{{downtime_id}} -H  "Content-Type: application/json" -H "DD-API-KEY: {{ api_key }}" -H "DD-APPLICATION-KEY: {{ app_salt_key }}"
{% endif %}

