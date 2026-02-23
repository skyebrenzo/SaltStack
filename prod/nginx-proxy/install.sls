{% from 'nginx-proxy/inc.sls' import log_dirs %}


nginx_proxy_install_logrotate_nginx:
  file.managed:
    - name: /etc/logrotate.d/nginx
    - source: salt://nginx-proxy/files/logrotate_nginx.jinja
    - template: jinja
    - defaults:
        log_dirs: {{ log_dirs }}


nginx_proxy_install_logrotate_nginx_cron:
  cron.present:
    - name: /sbin/logrotate /etc/logrotate.d/nginx
    - user: root
    - special: '@hourly'
