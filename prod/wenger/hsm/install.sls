{% set wenger_dir = '/data/utils' %}

{% set user = 'centos' %}
{% set group = 'devops' %}

hsm_gen_wenger_sh:
  file.managed:
    - name: {{ wenger_dir }}/sbin/wenger_hsm.sh
    - source: salt://wenger/files/wenger_hsm.jinja
    - template: jinja
    - user: {{ user }}
    - group: {{ group }}
    - mode: 750


