
{%
  from 'stackdriver/files/common_vars.jinja' import
    stype,
    with context
%}

{% if stype == 'nginx' or 'nginx' in stype or stype == 'tomcat' or 'tomcat' in stype %}

google_fluentd_stop:
  service.dead:
    - name: google-fluentd

{% endif -%}
