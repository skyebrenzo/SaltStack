{% set certs_src  =  'salt://_a_binaries/certs/' %}

nginx:
  pkg.installed:
    - fromrepo: epel

{% set nginx_cert_dir_exists = salt['file.directory_exists' ]('/etc/nginx/certs') %}

{% if not nginx_cert_dir_exists %}

/etc/nginx/certs:
  file.directory:
    - name: /etc/nginx/certs
    - mode:  750

{% else %}

nginx_cert_dir_exists:
  cmd.run:
    - name: echo "Directory exists"

{% endif %}

art_nginx.conf:
  file.managed:
    - name: /etc/nginx/conf.d/art_nginx.conf
    - source: salt://artifactory/files/art_nginx.jinja
    - template: jinja
    - defaults:
      cert: /etc/nginx/certs/elk-fe.crt
      key: /etc/nginx/certs/elk-fe.key
      hostname: {{ salt['grains.get']('fqdn', '') }}

nginx.conf:
  file.managed:
    - name: /etc/nginx/nginx.conf
    - source: salt://artifactory/files/nginx.conf

elk-fe.crt:
  file.managed:
    - name: /etc/nginx/certs/elk-fe.crt
    - source: {{ certs_src }}elk-fe.crt

elk-fe.key:
  file.managed:
    - name: /etc/nginx/certs/elk-fe.key
    - source: {{ certs_src }}elk-fe.key

nginx_running:
  service.running:
    - enable: True
