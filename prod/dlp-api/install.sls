{% from 'common/env_vars.sls' import stype %}
{% from 'dlp-api/inc.sls' import dlp_rpm,dlp_version %}

{% if dlp_rpm == true and 'tomcat' in stype %}

dlp_api_install:
  pkg.installed:
    - pkgs:
      - dlp-api: {{ dlp_version }}

{% endif %}
