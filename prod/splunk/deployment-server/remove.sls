{% set splunk_type = 'deployment-server' %}

{% import 'splunk/lib/vars.sls' as vars with context %}

{# what else ?? #}

include:
  - splunk.enterprise.remove