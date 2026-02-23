{% from 'common/env_vars.sls' import env,stype,pod_defaults,pod_config %}

{% if stype == 'nginx' or 'nginx' in stype %}

{% from 'nginx/inc.sls' import user,group,micros_conf_dir %}

{% set wechat_redirect = salt['pillar.get'](pod_defaults + ':wechat_redirect', false) %}
{% set wechat_redirect = salt['pillar.get'](pod_config + ':wechat_redirect', wechat_redirect) %}

{% if wechat_redirect == true %}

nginx_wechat_conf:
  file.managed:
    - name: {{ micros_conf_dir }}/micros_wechat.conf
    - source: salt://nginx/microservices/templates/wechat_micros.jinja
    - user: {{ user }}
    - group: {{ group }}
    - mode: 664
    - template: jinja
    - defaults:
        env: {{ env }}

{% endif %}

{% endif %}
