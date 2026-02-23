{% from 'common/env_vars.sls' import pod_defaults, pod_config %}
{% from 'orch/datadog/inc.sls' import env,hostname,domain,repo_base_url,pillar_default_file,api_key,app_salt_key,datadog_script,message,jira,pod_name,duration,datadog_enable,scope,monitor_tags %}

{% if datadog_enable != False %}
datadog_cancel_by_scope:
    cmd.run:
      - name: {{ datadog_script }} -a delete -k {{ api_key }} -p {{ app_salt_key }} -t {{ monitor_tags }} -s {{ scope }}

{% endif %}

