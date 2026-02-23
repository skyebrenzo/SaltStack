{% from 'integration-bridge/inc.sls' import ib_host %}

{% if ib_host %}
integration_bridge_service_stop:
  service.dead:
    - name: integration-bridge
{% endif %}
