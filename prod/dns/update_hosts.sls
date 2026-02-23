{% from 'common/env_vars.sls' import domain %}

{% set host_ip = salt['pillar.get']('host_ip', '') %}
{% set host_name = salt['pillar.get']('host_name', '') %}

dns_update_hosts:
  file.append:
    - name: /etc/hosts
    - text: {{ host_ip }}   {{ host_name }}.{{ domain }} {{ host_name }}

