{% from 'common/env_vars.sls' import stype %}

{% if stype == 'solr' or 'solr' in stype %}

solr_start:
  service.running:
    - name: solr
    - enable: False
    - full_restart: True

{% endif %}
