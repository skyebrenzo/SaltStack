{% from 'common/env_vars.sls' import stype with context %}
{% from 'common/env_vars.sls' import pod_config %}
{% set gke_migrated = salt['pillar.get'](pod_config + ':gke_migrated', False) %}

{% if not gke_migrated %}

{% if stype == 'nginx' or 'nginx' in stype %}
symphony_start_nginx:
  service.running:
    - name: nginx
    - enable: False
{% endif %}

{% if stype == 'tomcat' or 'tomcat' in stype %}

{% set tomcat_logs_dir = '/data/tomcat/logs' %}
{% set logrotate_conf = '/data/tomcat/config/logrotate_symphony_logs.conf' %}

symphony_logrotate_conf:
  file.managed:
    - name: {{ logrotate_conf }}
    - source: salt://symphony/files/logrotate_symphony_logs.jinja
    - template: jinja
    - mode: 644
    - user: root
    - group: root
    - defaults:
        tomcat_logs_dir: {{ tomcat_logs_dir }}

symphony_logrotate:
  cmd.run:
    - name: logrotate -f  {{ logrotate_conf }} ; echo done

symphony_start_tomcat:
  service.running:
    - name: tomcat

{% endif %}

{% if stype == 'xpod' or 'xpod' in stype %}
symphony_start_xpod_client:
  service.running:
    - name: xpod-client
    - enable: False
{% endif %}

{% endif %}
