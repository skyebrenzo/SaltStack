{% from 'common/env_vars.sls' import hostname,domain %}

{% set utils_dir = '/data/utils' %}
{% set user = 'root' %}
{% set group = 'root' %}
{% set script = 'check_services.sh' %}

common_check_services_script_copy:
  file.managed:
    - name: {{ utils_dir }}/{{ script }}
    - source: salt://common/files/{{ script }}
    - mode: 755
    - user: {{ user }}
    - group: {{ group }}

common_check_services_script_run:
  cmd.run:
    - name: sh {{ utils_dir }}/{{ script }}
    - runas: {{ user }}

