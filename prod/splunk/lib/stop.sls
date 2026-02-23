{% import 'splunk/lib/vars.sls' as vars with context %}

splunk_stop:
  cmd.run:
    - name: service {{ vars.systemd_name }} stop
    - onlyif: service {{ vars.systemd_name }} status |fgrep 'active (running)'