include:
  - tomcat.start
  - nginx.start
  - elk.logstash.start
  - monitor.client.sensu.restart
  - monitor.client.telegraf.start
  - infra.security.keystore.validate

{% set xpod_client = salt['grains.get']('xpod_client', False) %}
{% if xpod_client %}
check_tomcat_socket:
  cmd.run:
    - name: "curl -sSIk --connect-timeout 3 https://$(hostname):8443"
    - retry:
        attempts: 20
        interval: 30

symphony_xpod_start_client:
  service.running:
    - name: xpod-client
    - enable: False
{% endif %}
