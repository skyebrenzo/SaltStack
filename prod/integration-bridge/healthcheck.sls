{% from 'integration-bridge/inc.sls' import ib_host %}

{% if ib_host %}
/opt/symphony/ib-provisioning/healthcheck:
  cmd.run:
    - name: python /opt/symphony/ib-provisioning/install.py -st integration_bridge -f /data/symphony/ib/application.yaml -a all
    - cwd: /
{% endif %}
