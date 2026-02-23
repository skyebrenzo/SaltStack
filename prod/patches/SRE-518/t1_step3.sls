include:
  - hadoop.hbase_start
  - solr.start

{% from 'common/env_vars.sls' import stype %}
{% set services = {'hslave':'60010', 'solr':'8883'} %}

{% for service,port in services.items() %}
{% if stype == service or service in stype %}
check_{{ service }}_socket:
  cmd.run:
    - name: "nc -v $(hostname) {{ port }} <<<Q"
    - retry:
        attempts: 10
        interval: 30
{% endif -%}
{% endfor -%}
