{% set splunk_type = 'universal-forwarder' %}
{% import 'splunk/lib/vars.sls' as vars with context %}

{{ vars.splunk_path }}/etc/system/local/limits.conf:
  file.managed:
    - source: salt://splunk/lib/files/limits.jinja
    - user: {{ vars.splunk_system_user }}
    - group: {{ vars.splunk_system_group }}
    - mode: 0600
    - template: jinja

splunk_start:
  cmd.run:
    - name: systemctl restart {{ vars.systemd_name }}
    - runas: root