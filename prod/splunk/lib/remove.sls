{% include 'splunk/lib/stop.sls' with context %}

{% import 'splunk/lib/vars.sls' as vars with context %}

splunk_systemd_remove:
  cmd.run:
    - name: {{ vars.splunk_bin }} disable boot-start
    - runas: root
    - onlyif: test -d {{ vars.splunk_path }}

splunk_remove:
  pkg.removed:
    - name: {{ vars.rpm_name }}

splunk_dir:
  file.absent:
    - name: {{ vars.splunk_path }}

splunk_user_remove:
  user.absent:
    - name: splunk
    - purge: True
    - onlyif: test $(rpm -qa 'splunk*' | wc -l) -eq 0
