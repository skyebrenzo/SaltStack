{% from 'common/env_vars.sls' import stype %}

{% if stype == 'mt-hazelcast' or 'mt-hazelcast' in stype %}
include:
  - zk
  - zk.config_gen2
  - zk.config_load
{%  endif %}