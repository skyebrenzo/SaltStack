{% from 'common/env_vars.sls' import pod_defaults %}
{% set enable_telegraf = salt['pillar.get'](pod_defaults + ':telegraf:enable', false) %}

{% set splunk_type = 'universal-forwarder' %}

{% include 'splunk/lib/install.sls' with context %}

{% import 'splunk/lib/vars.sls' as vars with context %}

include:
  - splunk.universal-forwarder.update_kv

{{ vars.splunk_path }}/setfacl.sh:
  file.managed:
    - source: salt://splunk/lib/files/setfacl.sh.jinja
    - makedirs: True
    - user: {{ vars.splunk_system_user }}
    - group: {{ vars.splunk_system_group }}
    - mode: 0750
    - template: jinja

set_file_acl:
  cmd.run:
    - name: {{ vars.splunk_path }}/setfacl.sh
    - onchanges:
      - file: {{ vars.splunk_path }}/setfacl.sh

splunk_configure_deployment_server:
  cmd.run:
    - name: {{ vars.splunk_bin }} set deploy-poll {{ vars.splunk_deployment_server_host }}:{{ vars.splunk_deployment_server_port }} {{ vars.splunk_bin_auth }}
    - runas: {{ vars.splunk_system_user }}
    - unless: fgrep '{{ vars.splunk_deployment_server_host }}:{{ vars.splunk_deployment_server_port }}' {{ vars.splunk_path }}/etc/system/local/deploymentclient.conf


{% if enable_telegraf  %}

/etc/telegraf/telegraf.d/splunk.conf:
  file.managed:
    - source: salt://monitor/client/telegraf/templates/splunk.jinja
    - makedirs: True
    - user: telegraf
    - group: telegraf
    - mode: 0644
    - template: jinja

restart_telegraf:
  cmd.run:
    - name: service telegraf restart
    - onchanges:
        - file: /etc/telegraf/telegraf.d/splunk.conf

{% endif %}
