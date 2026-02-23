{% from 'common/env_vars.sls' import stype %}
{% from 'dlp-api/inc.sls' import dlp_rpm %}

{% if dlp_rpm == true and 'tomcat' in stype %}

dlp-api_start:
  service.running:
    - name: dlp-api

{% endif %}
