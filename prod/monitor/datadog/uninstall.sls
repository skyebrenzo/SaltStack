{% from 'monitor/datadog/inc.sls' import datadog_enable %}

{% if datadog_enable != False %} # Install only if enabled in the environment

datadog_agent_uninstall:
  pkg.removed:
    - name: datadog-agent

{% if salt['file.directory_exists']('/etc/datadog-agent') %}
datadog_config_removal:
  file.absent:
    - name: /etc/datadog-agent

{% endif %}
{% if salt['file.directory_exists']('/opt/datadog-agent') %}
datadog_opt_data_removal:
  file.absent:
    - name: /opt/datadog-agent

{% endif %}
{% endif %}

