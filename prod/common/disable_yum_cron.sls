{% from 'common/env_vars.sls' import cloud_provider  %}

{% if cloud_provider == 'gce' %}

common_disable_yum_cron:
  service.dead:
    - name: yum-cron
    - enable: False

{% endif %}
