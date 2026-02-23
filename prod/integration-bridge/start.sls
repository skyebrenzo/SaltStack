{% from 'integration-bridge/inc.sls' import ib_host %}

{% if ib_host %}
integration_bridge_service_enable:
  cmd.run:
  - name: systemctl enable integration-bridge
  - cwd : /

integration_bridge_service_start:
  cmd.run:
  - name: service integration-bridge start
  - cwd : /
{% endif %}
