{% from 'common/env_vars.sls' import pod_name,pod_config,stype_list,env %}

{% set minion = grains['id'] %}

{% if 'tomcat' in stype_list %}
{% set url = 'https://'+minion+':8443/webcontroller/HealthCheck/aggregated' %}
{% set checks = salt['cmd.run']('curl -ks '+url) %}
{% set checks = salt['jsonmod.json_decode'](checks) %}

{% if 'keystore' not in checks %}
aggregated_healthcheck_http_query_failed:
  test.fail_without_changes:
    - name: 'Aggreged healthcheck http query failed for {{minion}}!'
{% endif %} # keystore not in checks

{% for key in checks %}
{% set value = checks[key] %}

{% if value == false %}
aggregated_healthcheck_{{key}}_failed:
  test.fail_without_changes:
    - name: "{{key}}: {{value}}"
{% endif %} # value == false

{% endfor %} # for key in checks

{% endif %} # tomcat in stype_list