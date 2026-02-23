{% set allinone = salt['grains.get']('allinone', 'True') %}

{% set user = pillar['elk']['master']['kibana']['user'] %}
{% set group = pillar['elk']['master']['kibana']['group'] %}

{% set wenger_dir = '/data/utils' %}
{% set wenger_log_dir = wenger_dir + '/logs' %}

kibana_user:
  user.present:
    - name: kibana
    - shell: /sbin/nologin

kibana_service_conf:
  file.managed:
    - name: /etc/systemd/system/kibana.service
    - source: salt://elk/files/kibana_service.jinja
    - user: {{ user }}
    - group: {{ group }}
    - mode: 0644
    - template: jinja

kibana_service:
  service.running:
    - name: kibana
    - enable: False
    - full_restart: True

