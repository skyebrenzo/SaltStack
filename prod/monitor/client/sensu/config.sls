{% from 'monitor/common/inc.sls' import cert_path, sensu_enable -%}
{% if sensu_enable %}
{% set foxpass_api_key = salt['pillar.get']('pod_defaults:foxpass_api_key', '')  %}
{% set is_aws = salt['cmd']['run']('curl -s http://169.254.169.254/1.0/') -%}

/etc/profile.d/sensu.sh:
  file.managed:
    - contents: "export PATH=/opt/sensu/embedded/bin:$PATH"
    - makedirs: True
    - user: root
    - group: root
    - mode: 0755

/etc/sensu/conf.d/client.json:
  file.managed:
    - source: salt://monitor/client/sensu/templates/client.jinja
    - makedirs: True
    - user: root
    - group: root
    - mode: 0644
    - template: jinja

/etc/sensu/conf.d/rabbitmq.json:
  file.managed:
    - source: salt://monitor/client/sensu/templates/rabbitmq.jinja
    - makedirs: True
    - user: root
    - group: root
    - mode: 0644
    - template: jinja

/etc/sensu/ssl/cert.pem:
  file.managed:
    - source: {{ cert_path }}/client-cert.pem
    - makedirs: True
    - user: root
    - group: root
    - mode: 0644

/etc/sensu/ssl/key.pem:
  file.managed:
    - source: {{ cert_path }}/client-key.pem
    - makedirs: True
    - user: root
    - group: root
    - mode: 0644

/etc/sensu/plugins/symphony:
  file.recurse:
    - source: salt://monitor/client/sensu/checks
    - include_pat: "check*"
    - exclude_pat: "*.py"
    - user: root
    - group: root
    - dir_mode: 0755
    - file_mode: 0755

/etc/sensu/plugins/symphony/check-rtc-microservices-status.py:
  file.managed:
    - source: salt://monitor/client/sensu/checks/check-rtc-microservices-status.py
    - user: root
    - group: root
    - mode: 0755

/etc/sensu/plugins/symphony/check-agent-aggregate.sh:
  file.managed:
    - source: salt://monitor/client/sensu/checks/check-agent-aggregate.sh
    - user: root
    - group: root
    - mode: 0755

/opt/sensu/util/check-cloud-status.py:
  file.managed:
    - source: salt://monitor/client/sensu/checks/check-cloud-status.py
    - user: root
    - group: root
    - mode: 0755

/opt/sensu/util/check_datafeed_microservices.py:
  file.managed:
    - source: salt://monitor/client/sensu/checks/check_datafeed_microservices.py
    - user: root
    - group: root
    - mode: 0755

{% if 'meta-data' in is_aws %}
/etc/sensu/plugins/symphony/check_foxpass_public_key.sh:
  file.managed:
    - source: salt://monitor/client/sensu/jinja_checks/check_foxpass_public_key_aws.sh.jinja
    - user: root
    - group: root
    - mode: 0755
    - template: jinja
    - defaults:
        foxpass_api_key: {{ foxpass_api_key }}
{% else %}
/etc/sensu/plugins/symphony/check_foxpass_public_key.sh:
  file.managed:
    - source: salt://monitor/client/sensu/jinja_checks/check_foxpass_public_key_gce.sh.jinja
    - user: root
    - group: root
    - mode: 0755
    - template: jinja
    - defaults:
        foxpass_api_key: {{ foxpass_api_key }}
{% endif %}

systemd_daemon_reload:
  cmd.run:
    - name: systemctl daemon-reload

sensu_client_restart:
  cmd.run:
    - name: systemctl restart sensu-client

sensu_client_enable:
  service.running:
    - name: sensu-client
    - enable: False
{% endif %}