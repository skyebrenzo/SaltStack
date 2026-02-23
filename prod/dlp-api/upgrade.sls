{% from 'common/env_vars.sls' import stype %}
{% from 'dlp-api/inc.sls' import dlp_rpm %}

{% if dlp_rpm == true and 'tomcat' in stype %}

include:
  - dlp-api.stop
  - dlp-api.uninstall
  - dlp-api.install
  - dlp-api.config
  - dlp-api.start

{% endif %}
