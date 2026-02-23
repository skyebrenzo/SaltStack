
{%
  from 'monitor/client/fluentd/common/common_vars.jinja' import
    stype,
    with context
%}

{% if stype == 'nginx' or 'nginx' in stype or stype == 'tomcat' or 'tomcat' in stype or stype == 'ensrapi' or 'ensrapi' in stype or stype == 'ensds' or 'ensds' in stype %}

google_fluentd_wait:
  cmd.run:
    - name: echo "."; sleep 30; echo "."; sleep 30; echo "."

google_fluentd_starting:
  service.running:
    - name: google-fluentd
    - reload: True

{% endif -%}
