{% import 'splunk/lib/vars.sls' as vars %}

{% if vars.splunk_type == 'heavy-forwarder' %}
include:
  - splunk.heavy-forwarder
{% elif vars.splunk_type == 'deployment-server' %}
include:
  - splunk.deployment-server
{% elif vars.splunk_type == 'enterprise' %}
include:
  - splunk.enterprise
{% else %}
include:
  - splunk.universal-forwarder
{% endif %}