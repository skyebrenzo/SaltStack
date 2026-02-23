{% from 'integration-bridge/inc.sls' import ib_host %}

{% if ib_host %}
include:
  - integration-bridge.stop
  - integration-bridge.uninstall
  - integration-bridge.deploy
  - integration-bridge.provisioning
  - integration-bridge.repair-tomcat-directory
  - integration-bridge.start
{% endif %}
