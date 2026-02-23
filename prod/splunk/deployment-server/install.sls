{% set splunk_type = 'deployment-server' %}

{% include 'splunk/enterprise/install.sls' with context %}

{% import 'splunk/lib/vars.sls' as vars with context %}

splunk_license_file:
  file.managed:
    - name: {{ vars.splunk_path }}/etc/deployment-apps/splunkclouduf.spl
    - user: {{ vars.splunk_system_user }}
    - group: {{ vars.splunk_system_group }}
    - mode: 0400
    - contents_pillar: splunk:uf:splunkclouduf_spl

splunk_license_file_decompress:
  cmd.run:
    - name: tar xvf splunkclouduf.spl
    - cwd: {{ vars.splunk_path }}/etc/deployment-apps
    - onchanges:
      - file: splunk_license_file

splunk_configure_license:
  cmd.run:
    - name: {{ vars.splunk_bin }} install app {{ vars.splunk_path }}/etc/deployment-apps/splunkclouduf.spl -update 1 {{ vars.splunk_bin_auth }}
    - runas: {{ vars.splunk_system_user }}
    - onchanges:
      - file: splunk_license_file

splunk_restart:
  cmd.run:
    - name: service {{ vars.systemd_name }} restart
    - runas: root
    - onchanges_any:
      - cmd: splunk_configure_license
