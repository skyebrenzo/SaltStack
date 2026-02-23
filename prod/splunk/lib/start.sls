{% import 'splunk/lib/vars.sls' as vars with context %}

splunk_start:
  cmd.run:
    - name: service {{ vars.systemd_name }} start
    - unless: service {{ vars.systemd_name }} status |fgrep 'active (running)'