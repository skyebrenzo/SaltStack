{% set splunk_type = 'heavy-forwarder' %}

{% import 'splunk/lib/vars.sls' as vars with context %}

include:
  - splunk.enterprise.remove