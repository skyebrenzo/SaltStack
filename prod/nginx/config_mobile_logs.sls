{% from 'common/env_vars.sls' import stype,pod_config %}

{% if stype == 'nginx' or 'nginx' in stype %}

{% from 'nginx/inc.sls' import user,group %}

{% set enable_mobile_upload = salt['pillar.get'](pod_config + ':enable_mobile_logs', false) %}

{% if enable_mobile_upload == true %}

{% set mobile_upload_url = salt['pillar.get'](pod_config + ':mobile_upload_url',  'https://ujusf30sb1.execute-api.us-west-2.amazonaws.com/sym-mobile-logs-uploader-lambda') %}

nginx_mobile_logs_conf:
  file.managed:
    - name: /etc/nginx/webapps/webapp_mobile_logs.conf
    - source: salt://nginx/files/nginx_mobile_logs_config.jinja
    - user: {{ user }}
    - group: {{ group }}
    - mode: 0440
    - template: jinja
    - defaults:
        mobile_upload_url: {{ mobile_upload_url }}

{% endif %}

{% endif %}
