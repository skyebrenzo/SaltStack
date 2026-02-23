{% from 'monitor/common/inc.sls' import sensu_enable -%}

{% if sensu_enable %}
sensu_sudoers_conf:
  file.managed:
    - name: /etc/sudoers.d/sensu
    - contents: |
        Defaults:sensu !requiretty
        Defaults:sensu secure_path = /usr/local/sbin:/usr/local/bin:/sbin:/bin:/usr/sbin:/usr/bin
        sensu ALL = NOPASSWD: /etc/sensu/plugins/check-jvm-metrics.rb
        sensu ALL = NOPASSWD: /usr/java/latest/bin/jps
        sensu ALL = NOPASSWD: /usr/java/latest/bin/jstat
        sensu ALL = NOPASSWD: /etc/sensu/plugins/check_strongswan.rb
        sensu ALL = (unboundid) NOPASSWD: /etc/sensu/plugins/symphony/check-es-log.py
        sensu ALL = (unboundid) NOPASSWD: /etc/sensu/plugins/symphony/check-es-ds-replication.py
        sensu ALL = NOPASSWD: /usr/bin/systemctl stop integration-bridge, /usr/bin/systemctl start integration-bridge
        sensu ALL = NOPASSWD: /usr/bin/systemctl stop logstash, /usr/bin/systemctl start logstash
{% endif %}