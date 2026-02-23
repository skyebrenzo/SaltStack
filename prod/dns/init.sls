{% from 'common/env_vars.sls' import cloud_provider with context %}

include:
{% if cloud_provider == 'gce' %}
  - dns.init_gce
{% else %}
  - dns.init_default
{% endif %}

