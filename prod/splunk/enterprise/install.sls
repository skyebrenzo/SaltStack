{% set splunk_type = 'enterprise' %}

# Update transparent hugepages and ulimit settings only for Splunk enterprise installs
splunk_ulimit_conf:
  file.managed:
    - name: /etc/security/limits.d/splunk.conf
    - source: salt://splunk/lib/files/ulimit_splunk.conf
    - user: root
    - group: root
    - mode: '0644'

configure_pam_su:
  file.line:
    - name: /etc/pam.d/su
    - mode: insert
    - location: end
    - content: session         required        pam_limits.so
    - unless: 
      - grep "session\s\+required\s\+pam_limits.so" /etc/pam.d/su

install_systemd_disable_thp:
  file.managed:
    - name: /etc/systemd/system/disable-thp.service
    - source: salt://splunk/lib/files/disable-thp.service
    - user: root
    - group: root
    - mode: '0644'
  module.run:
    - name: service.systemctl_reload
    - onchanges:
      - file: /etc/systemd/system/disable-thp.service
  cmd.run:
    - name: systemctl start disable-thp
    - onchanges:
      - file: /etc/systemd/system/disable-thp.service
  service.dead:
    - name: disable-thp
    - enable: True

{% include 'splunk/lib/install.sls' with context %}
