{% from 'common/env_vars.sls' import pod_config,pod_defaults %}

{% set hosts_list = salt['pillar.get'](pod_config + ':local_etc_hosts') %}
{% if hosts_list is not defined or hosts_list == '' %}
{% set hosts_list = salt['pillar.get'](pod_defaults + ':local_etc_hosts') %}
{% endif %}

dns_local_etc_host:
  file.blockreplace:
    - name: /etc/hosts
    - marker_start: "# START managed zone: local etc hosts -DO-NOT-EDIT-"
    - marker_end: "# END managed zone: local etc hosts --"
    - append_if_not_found: True
    - backup: '.bak'
    - show_changes: True
    - unless: test -f /.dockerenv

{% for ea in hosts_list %}
{% set idx = loop.index|string -%}
{% set host = ea['host'] %}
{% set domain = ea['domain'] %}
{% set ip = ea['ip'] %}

#dns_local_etc_host_test_{{ idx }}:
#  cmd.run:
#    - name: echo "ip:"" {{ ip }}"

dns_local_etc_host_accumulator_{{ idx }}:
  file.accumulated:
    - filename: /etc/hosts
    - name: local-etc-hosts-accumulator
    - text: "{{ ip }}	{{ host }}.{{ domain }} {{ host }}"
    - require_in:
      - file: dns_local_etc_host

{% endfor %}
 
