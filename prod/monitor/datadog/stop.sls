{% from 'monitor/datadog/inc.sls' import datadog_enable %}

{% if datadog_enable != False  %} # Install only if enabled in the environment

datadog_agent_stop:
  service.dead:
    - name: datadog-agent

{% endif %}
