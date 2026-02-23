{% from 'common/env_vars.sls' import env,hostname,domain,pod_name  with context %}
{% from 'ensemble/rapi/env_vars.sls' import app_name,user,group,conf_dir,dir_es with context %}

ensemble_rapi_es_search_properties:
  file.managed:
    - name: {{ conf_dir }}/elastic-search.properties
    - source: salt://ensemble/rapi/files/elastic-search.properties
    - user: {{ user }}
    - group: {{ group }}
    - mode: 755
    - template: jinja
    - defaults:
        es_isEnabled: False
        es_uri: 'please define in salt pillar'
        es_healthcheck_enabled: False
    - context:
      {% for k, v in dir_es.iteritems() %}
        es_{{ k }}: '{{ v }}'
      {% endfor %}
    - listen_in:
        - service: {{ app_name }}

ensemble_rapi_es_{{ app_name }}_start:
  service.running:
    - name: {{ app_name }}
    - enable: True
    - restart: True

