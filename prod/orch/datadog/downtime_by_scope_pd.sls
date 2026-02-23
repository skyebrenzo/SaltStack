{% from 'common/env_vars.sls' import pod_defaults, pod_config %}
{% from 'orch/datadog/inc.sls' import env,hostname,domain,repo_base_url,pillar_default_file,api_key,app_salt_key,datadog_script,message,jira,pod_name,duration,datadog_enable,scope,monitor_tags,monitor_id %}

{% if datadog_enable != False %}
{% set message =  message ~" - Jira= "~ jira %}
datadog_downtime_by_scope:
    cmd.run:
     - name: >-
         /usr/bin/curl -X POST "https://api.us5.datadoghq.com/api/v1/downtime" -H  "Content-Type: application/json" -H "DD-API-KEY: {{ api_key }}" -H "DD-APPLICATION-KEY: {{ app_salt_key }}" -d '{ "end": '"{{ duration }}"', "message": "{{ message }}", "monitor_id": '"{{ monitor_id }}"', "monitor_tags": [ "{{ monitor_tags}}" ], "scope": [ "{{scope}}" ]}'
{% endif %}

