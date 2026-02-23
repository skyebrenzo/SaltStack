include:
  - hadoop.hadoop_start
  - mongo.start


{% from 'common/env_vars.sls' import stype %}
{% set solr_boot = salt['grains.get']('solr_boot', False) -%}

{% if stype == 'solr_boot' or 'solr_boot' in stype or solr_boot %}
solr_start:
  service.running:
    - name: solr
    - enable: False
    - full_restart: True
{% endif %}

{% if stype == 'solr_boot' or 'solr_boot' in stype or solr_boot %}
check_solr_socket:
  cmd.run:
    - name: "nc -v $(hostname) 8883 <<<Q"
    - retry:
        attempts: 10
        interval: 30
{% endif %}


{% set services = {'hslave':'50010', 'hmaster': '50470', 'mongo':'27017'} %}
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
