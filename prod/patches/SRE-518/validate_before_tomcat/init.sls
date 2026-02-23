{% from 'common/env_vars.sls' import stype %}
{% set services = {'mongo' : '27017','hslave':'60010','hmaster':'50470','solr':'8883'} %}


{% for service,port in services.items() %}
{% if stype == service or service in stype %}
check_{{ service }}_before_tomcat:
  cmd.run:
    - name: curl -k --fail -sS localhost:{{ port }}
    - retry:
        attempts: 10
        interval: 30
{% endif -%}
{% endfor -%}
