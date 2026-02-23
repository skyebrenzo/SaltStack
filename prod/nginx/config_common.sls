{% from 'common/env_vars.sls' import env,stype %}
{% from 'nginx/inc.sls' import user,group,
                               logs_dir,conf_dir,certs_dir,
                               webapps_conf_dir,micros_conf_dir %}

nginx_conf_dir:
  file.directory:
    - name: {{ conf_dir }}
    - user: {{ user }}
    - group: {{ group }}
    - dir_mode: 0755
    - makedirs: True
    - recurse:
      - user
      - group

nginx_webapps_conf_dir:
  file.directory:
    - name: {{ webapps_conf_dir }}
    - user: {{ user }}
    - group: {{ group }}
    - dir_mode: 0755
    - makedirs: True
    - recurse:
      - user
      - group

nginx_micros_conf_dir:
  file.directory:
    - name: {{ micros_conf_dir }}
    - user: {{ user }}
    - group: {{ group }}
    - dir_mode: 0755
    - makedirs: True
    - recurse:
      - user
      - group

nginx_certs_dir:
  file.directory:
    - name: {{ certs_dir }}
    - user: {{ user }}
    - group: {{ group }}
    - dir_mode: 0755
    - makedirs: True
    - recurse:
      - user
      - group

nginx_logs_dir:
  file.directory:
    - name: {{ logs_dir }}
    - user: {{ user }}
    - group: {{ group }}
    - dir_mode: 0755
    - makedirs: True
    - recurse:
      - user
      - group

nginx_logrotate:
  file.managed:
    - name: /etc/logrotate.d/nginx
    - source: salt://nginx/files/logrotate_nginx
    - user: root
    - group: root
    - mode: 0440
    - template: jinja
    - defaults:
        logs: {{ logs_dir }}/*log
        user: {{ user }}
        group: {{ group }}

nginx_version_status:
  file.directory:
    - name: /data/nginx/version
    - user: {{ user }}
    - group: {{ group }}
    - dir_mode: 0755
    - makedirs: True
  cmd.script:
    - source: salt://nginx/files/create_nginx_version_file.sh
    - args: /data/nginx/version/version.json

