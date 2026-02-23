{% from 'common/env_vars.sls' import env,stype %}
{% from 'nginx/inc.sls' import user,group,
                               logs_dir,conf_dir,certs_dir,
                               webapps_conf_dir,micros_conf_dir %}

nginx_logrotate:
  file.managed:
    - name: /etc/logrotate.d/nginx
    - source: salt://logrotate/files/nginx.jinja
    - user: root
    - group: root
    - mode: 0440
    - template: jinja
    - defaults:
        logs: {{ logs_dir }}/*log
        user: {{ user }}
        group: {{ group }}
        