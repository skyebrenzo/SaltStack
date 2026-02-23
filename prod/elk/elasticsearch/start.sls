{% from 'common/env_vars.sls' import stype with context %}

{% if stype == 'elasticsearch' or 'elasticsearch' in stype %}

elasticsearch_start:
  service.running:
    - name: elasticsearch
    - enable: False

{% endif %}
