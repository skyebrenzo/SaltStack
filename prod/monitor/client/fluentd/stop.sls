
{%
  from 'monitor/client/fluentd/common/common_vars.jinja' import
    stype,
    with context
%}

{% if stype == 'nginx' or 'nginx' in stype or stype == 'tomcat' or 'tomcat' in stype %}

google_fluentd_stop:
  service.dead:
    - name: google-fluentd

kill-orphaned-fluentd-processes:
  cmd.run:
    - name: killall /opt/google-fluentd/embedded/bin/ruby || exit 0

{% endif -%}
