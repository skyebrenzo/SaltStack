
{% from 'common/env_vars.sls' import pod_defaults, pod_config %}
{% from 'orch/datadog/inc.sls' import env,hostname,pod_name,domain,repo_base_url,pod_name,pillar_default_file,api_key,app_salt_key,datadog_script,datadog_enable %}

{% if datadog_enable %}
datadog_dowtime_list_all:
    cmd.run:
      - name: {{ datadog_script }} -a list -k {{ api_key }} -p {{ app_salt_key }}
{% endif %}

