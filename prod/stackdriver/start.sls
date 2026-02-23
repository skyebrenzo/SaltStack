
{%
  from 'stackdriver/files/common_vars.jinja' import
    stype,
    with context
%}

{% if stype == 'nginx' or 'nginx' in stype or stype == 'tomcat' or 'tomcat' in stype %}

google_fluentd_wait:
  cmd.run:
    - name: echo "."; sleep 30; echo "."; sleep 30; echo "."

google_fluentd_stopping:
  service.dead:
    - name: google-fluentd

google_fluentd_starting:
  service.running:
    - name: google-fluentd
    - reload: True

{% endif -%}
