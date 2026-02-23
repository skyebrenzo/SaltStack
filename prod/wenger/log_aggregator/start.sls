{% from 'common/env_vars.sls' import stype with context %}

{% if stype == 'log_aggregator' or 'log_aggregator' in stype %}

log-aggregator:
  service.running:
    - enable: False

{% endif %}
