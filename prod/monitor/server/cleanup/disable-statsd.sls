# We're no longer using the Graphite service, sensu handler
# and InfluxDB database for metrics, or the statsd service.

# Simply ensure the old Statsd service is no longer running,
# but don't remove any packages or configuration files.
disable_old_statsd_service:
  service.dead:
    - name: statsd
    - enable: False
