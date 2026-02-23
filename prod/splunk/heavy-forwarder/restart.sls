{% set splunk_type = 'heavy-forwarder' %}

{% include 'splunk/lib/restart.sls' with context %}
