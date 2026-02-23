{% from 'integration-bridge/inc.sls' import apps, base, ib_host %}

{% if ib_host %}
include:
  - integration-bridge.stop

uninstall_integration_bridge_base_packages:
  pkg.removed:
    - pkgs:
    {% for package, version in base.iteritems() %}
      - {{ package }}
    {% endfor %}

uninstall_integration_bridge_apps:
  pkg.removed:
    - pkgs:
    {% for app, appinfo in apps.iteritems() %}
      - {{ app }}
    {% endfor %}

disable_integration_bridge_monitoring:
  grains.present:
    - name: integration-bridge_monitoring
    - value: False

{% endif %}
