{% from 'common/env_vars.sls' import cloud_provider %}

{% if cloud_provider == 'gce' -%}
logrotate_config_gcloud:
  file.managed:
    - name: /etc/logrotate.d/gcloud
    - source: salt://logrotate/files/gcloud.jinja
    - template: jinja
    - defaults:
        cloud_provider:  {{ cloud_provider }}

{% endif -%}
