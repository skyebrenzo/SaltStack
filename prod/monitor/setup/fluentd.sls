{#
  init the server to allow influx to be installed
-#}
{% from 'common/env_vars.sls' import stype, hostname -%}
{% if hz_server is not defined or hz_server == '' %}
    {% set hz_server = salt['grains.get']('hz_server', False) %}
{% endif %}
{% if (stype == 'tomcat' or 'tomcat' in stype) and hz_server != True -%}
    {% if stype != 'fluentd' and 'fluentd' not in stype -%}
        {% set fake = salt['grains.append']('stype', 'fluentd') -%}
        {% set fake = salt['grains.append']('sroles', 'fluentd') -%}
return_changed_vars:
  test.succeed_with_changes
    {% else -%}
return_did_nothing:
  test.succeed_without_changes
    {%  endif -%}
{%  endif -%}