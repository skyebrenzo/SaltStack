
{% from 'monitor/datadog/inc.sls' import datadog_enable %}

{% if datadog_enable != False  %} #Only if enabled in the environment

include:
  - monitor.datadog.stop
  - monitor.datadog.start

{% endif %}
