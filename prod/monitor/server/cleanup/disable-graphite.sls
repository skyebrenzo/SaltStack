# We're no longer using the Graphite service, sensu handler
# and InfluxDB database for metrics, or the statsd service.

# Simply ensure old Graphite services are no longer running,
# but don't remove any packages or configuration files.

# This is a python process running as user "graphite" and
# listening on ports 2003 and 2004 -- ensure it's stopped.
disable_old_carbon-cache_service:
  service.dead:
    - name: carbon-cache
    - enable: False

# Graphite webapp, port 8080 in addition to 80 and 443. Ports
# not in use even where/when graphite service is and running.
disable_httpd_service:
  service.dead:
    - name: httpd
    - enable: False

# On some machine there's two alternative services on the same
# 2003/2004 port(s) -- ensure these are stopped too if present.
disable_other_graphite_services_1:
  service.dead:
    - name: carbon-relay
    - enable: False

disable_other_graphite_services_2:
  service.dead:
    - name: carbon-c-relay
    - enable: False

# Another service (not found) disablement moved here from stop.sls
disable_other_graphite_services_3:
  service.dead:
    - name: carbon-aggregator
    - enable: False
