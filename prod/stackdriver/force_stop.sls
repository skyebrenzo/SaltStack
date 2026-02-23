#----------------------------------------------------------------------------
# Force stop google-fluentd  by killing its processes
#----------------------------------------------------------------------------

{%
  from 'stackdriver/files/common_vars.jinja' import
    stype,
    with context
%}

{% if stype == 'nginx' or 'nginx' in stype or stype == 'tomcat' or 'tomcat' in stype %}

google_fluentd_force_stop:
  module.run:
    - name: ps.pkill
    - pattern: /opt/google-fluentd/embedded/bin/ruby
    - signal: 9
    - full: true

{% endif -%}
