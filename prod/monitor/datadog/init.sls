# ==========================================================
# Salt formula to manage datadog agent
# ==========================================================


include:
  - monitor.datadog.downtime_minion_5min  
  - monitor.datadog.stop
  - monitor.datadog.uninstall
  - monitor.datadog.install
  - monitor.datadog.config
  - monitor.datadog.start
