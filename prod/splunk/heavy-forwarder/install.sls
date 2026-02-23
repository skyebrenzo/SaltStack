{% set splunk_type = 'heavy-forwarder' %}

{% include 'splunk/enterprise/install.sls' with context %}

{% import 'splunk/lib/vars.sls' as vars with context %}

splunk_configure_deployment_server:
  cmd.run:
    - name: {{ vars.splunk_bin }} set deploy-poll {{ vars.splunk_deployment_server_host }}:{{ vars.splunk_deployment_server_port }} {{ vars.splunk_bin_auth }}
    - runas: {{ vars.splunk_system_user }}
    - unless: fgrep '{{ vars.splunk_deployment_server_host }}:{{ vars.splunk_deployment_server_port }}' {{ vars.splunk_path }}/etc/system/local/deploymentclient.conf

# TODO: for heavy forwarder we will need license file for production.  See universal-forwarder for example.

splunk_restart:
  cmd.run:
    - name: service {{ vars.systemd_name }} restart
    - runas: root
    - onchanges_any:
      - cmd: splunk_configure_deployment_server