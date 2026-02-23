google_fluentd_uninstall:
  pkg.removed:
    - name: google-fluentd
    
google_fluentd_remove_files:
  cmd.run:
    - name: rm -rf /opt/google-fluentd/ /etc/google-fluentd/ /data/google-fluentd/ /etc/google/auth/application_default_credentials.json /etc/google/auth/performance_analytics_credentials.json
