{% from 'common/env_vars.sls' import stype, hostname -%}
{% if stype == 'monitor-server' or 'monitor-server' in stype -%}

include:
  - .redis
  - .erlang
  - .rabbitmq
  - .core
  - .pagerduty
  - .uchiwa

{% endif -%}
