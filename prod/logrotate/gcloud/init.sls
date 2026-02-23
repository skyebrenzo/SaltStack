{% from 'common/env_vars.sls' import cloud_provider %}

{% if cloud_provider == 'gce' -%}
include:
  - logrotate.install
  - logrotate.gcloud.config
{% endif -%}
