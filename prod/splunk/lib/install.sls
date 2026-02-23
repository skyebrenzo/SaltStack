{% import 'splunk/lib/vars.sls' as vars with context %}

splunk_install:
  pkg.installed:
    - name: {{ vars.rpm_name }}
    - fromrepo: symphony_services

splunk_install_user-seed_conf:
  file.managed:
    - name: {{ vars.splunk_path }}/etc/system/local/user-seed.conf
    - user: {{ vars.splunk_system_user }}
    - group: {{ vars.splunk_system_group }}
    - mode: 0600
    - contents_pillar: splunk:etc:system:local:user-seed_conf
    - unless: test -f {{ vars.splunk_path }}/etc/passwd

splunk_accept_terms:
  cmd.run:
    - name: {{ vars.splunk_bin }} status --accept-license --answer-yes --no-prompt || true
    - runas: {{ vars.splunk_system_user }}
    - onlyif: test -f {{ vars.splunk_path }}/ftr

splunk_systemd:
  cmd.run:
    - name: |
        {{ vars.splunk_bin }} stop
        {{ vars.splunk_bin }} enable boot-start -systemd-managed 1 -user {{ vars.splunk_system_user }}
    - unless: test -f /etc/systemd/system/{{ vars.systemd_name }}.service && test -f /etc/systemd/system/multi-user.target.wants/{{ vars.systemd_name }}.service

splunk_configure_user:
  cmd.run:
    - name: {{ vars.splunk_bin }} edit user {{ vars.splunk_admin_username }} -password {{ vars.splunk_admin_password }} -role admin {{ vars.splunk_bin_auth }}
    - runas: {{ vars.splunk_system_user }}
    - unless: test -f {{ vars.splunk_path }}/etc/passwd

splunk_start:
  cmd.run:
    - name: |
        service {{ vars.systemd_name }} start
        for i in {1..20}; do if {{ vars.splunk_bin }} status |grep 'splunkd is running'; then exit 0; else sleep 3; fi; done; exit 1;
    - unless: service {{ vars.systemd_name }} status |fgrep 'active (running)'
