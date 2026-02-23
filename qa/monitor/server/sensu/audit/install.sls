{% from 'monitor/common/inc.sls' import monitoring_host, sensu_api_key -%}
{% set SENSU_AUDIT = "sensu_alert_auditor" %}
{% set SENSU_AUDIT_FILE = "/data/sensu/data/sensu_audit_file.log" %}

m_s_s_a_install_audit_script:
  file.managed:
     - name: /data/bin/validate_client.sh
     - source: salt://monitor/client/sensu/utils/bin/validate_client.sh
     - user: sensu
     - group: sensu
     - dir_mode: 755
     - file_mode: 755
     - recurse:
       - user
       - group
       - mode

{# needs to run as root or cant execute salt-key. TODO: fix sudoers later -#}
m_s_s_a_audit_cron:
  cron.present:
    - name: sh /data/bin/validate_client.sh -h={{ monitoring_host }} -k={{ sensu_api_key }} -v=true> {{ SENSU_AUDIT_FILE }} 2>&1
    - identifier: {{ SENSU_AUDIT }}
    - user: root
    - hour: '*/6'
