{% from 'common/env_vars.sls' import stype %}

{% if stype == 'solr' or 'solr' in stype %}

solr_stop:
  cmd.run:
    - name: 'service solr stop'

{% endif %}
