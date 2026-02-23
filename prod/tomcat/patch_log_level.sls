{% from 'common/env_vars.sls' import env,hostname,domain,pod_config %}
{% from 'tomcat/inc.sls' import webapps_list,webclients_list,
                                rpm_install_webapps,rpm_install_webclients,
                                rpm_webapp_prefix,rpm_webclient_prefix %}

{% set user = 'tomcat' %}
{% set group = 'tomcat' %}

{% if env == 'prod' or env == 'uat' %}
{% set log_level = salt['pillar.get'](pod_config + ':sbe_log_level', 'INFO') %}
{% else %}
{% set log_level = salt['pillar.get'](pod_config + ':sbe_log_level', 'DEBUG') %}
{% endif %}

tomcat_log4j_xml:
  file.managed:
    - name: /data/tomcat/config/log4j.xml
    - source: salt://tomcat/files/log4j.jinja
    - template: jinja
    - user: {{ user }}
    - group: {{ group }}
    - mode: 644
    - defaults:
        log_level: {{ log_level }}

