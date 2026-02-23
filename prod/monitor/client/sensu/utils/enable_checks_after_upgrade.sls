{% from 'monitor/common/inc.sls' import sensu_enable -%}
{% if sensu_enable %}
enable_checks_after_upgrade:
  cmd.run:
    - name: >
        /opt/sensu/util/enable_checks_after_upgrade.sh

disable_checks_after_48h:
  cmd.run:
    - name: >
        at now + 2 days -f /opt/sensu/util/disable_checks_after_upgrade.sh
{% endif %}