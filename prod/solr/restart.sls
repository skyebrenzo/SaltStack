{% from 'common/env_vars.sls' import stype %}

{% if stype == 'solr' or 'solr' in stype %}

solr_restart:
  cmd.run:
    - name: 'systemctl restart solr'

{% endif %}

