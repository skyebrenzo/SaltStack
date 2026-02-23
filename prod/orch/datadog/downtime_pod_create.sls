{% from 'common/env_vars.sls' import pod_defaults, pod_config %}
{% from 'orch/datadog/inc.sls' import env,hostname,domain,repo_base_url,pillar_default_file,api_key,app_salt_key,datadog_script,message,jira,pod_name,duration,datadog_enable %}

{% if datadog_enable %}
datadog_downtime_hosts_of_pod:
    cmd.run:
      - name: {{ datadog_script }} -a create -k {{ api_key }} -p {{ app_salt_key }} -d "{{ duration }}" -m "{{ message }}" -j "{{ jira }}" -s {{ pod_name }} -F True

datadog_downtime_pod_name:
    cmd.run:
      - name: {{ datadog_script }} -a create -k {{ api_key }} -p {{ app_salt_key }} -d "{{ duration }}" -m "{{ message }}" -j "{{ jira }}" -s pod_name:{{ pod_name }}
{% endif %}

