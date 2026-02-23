{% from 'monitor/datadog/inc.sls' import datadog_enable %}

{% if datadog_enable != False %} # Install only if enabled in the environment


wait_for_systemd_unit:
  cmd.run:
    - name: systemctl is-enabled datadog-agent
    - timeout: 10
    - unless: systemctl is-enabled datadog-agent | grep -q '^enabled'

datadog_agent_start:
  service.running:
    - name: datadog-agent
    - enable: True
    - require:
      - cmd: wait_for_systemd_unit
{% endif %}
