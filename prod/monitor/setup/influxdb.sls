{#
  init the server to allow influx to be installed
-#}
{% from 'common/env_vars.sls' import stype, hostname -%}
{% if stype != 'influxdb' and 'influxdb' not in stype -%}
    {% set fake = salt['grains.append']('stype', 'influxdb') -%}
    {% set fake = salt['grains.append']('sroles', 'influxdb') -%}
return_changed_vars:
  test.succeed_with_changes
{% else -%}
return_did_nothing:
  test.succeed_without_changes
{%  endif -%}

