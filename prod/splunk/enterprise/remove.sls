{% set splunk_type = 'enterprise' %}

{% include 'splunk/lib/remove.sls' with context %}

# Only update transparent hugepages and ulimit settings for Splunk enterprise installs
remove_disable_thp_systemd:
  service.dead:
    - name: disable-thp
    - enable: False

remove_disable_thp_systemd_service:
  file.absent:
    - name: /etc/systemd/system/disable-thp.service

remove_splunk_ulimit_conf:
  file.absent:
    - name: /etc/security/limits.d/splunk.conf
