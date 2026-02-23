{% from 'monitor/datadog/inc.sls' import install_version,rpm_path,dd_gpg_key,datadog_enable,datadog_rpm_url,datadog_agent_version %}

{% if datadog_enable != False  %} # Install only if enabled in the environment

# ===========================================================================================
# Sync down all of the dynamic modules from the file server for a specific environment.
# This function synchronizes custom modules, states, beacons, grains, returners, output modules, renderers, and utils.
# ===========================================================================================
datadog_utility_state_sync_all:
  module.run:
    - name: saltutil.sync_all
    - refresh: True

datadog_package_repo:
    pkgrepo.managed:
    - humanname: "Datadog, Inc."
    - baseurl: {{ datadog_rpm_url }}/{{ rpm_path }}/{{ grains['cpuarch'] }}
    - name: datadog
    - gpgcheck: '1'
    - gpgkey: {{ dd_gpg_key }}
    - sslverify: '1'


datadog_agent_install:
    pkg.installed:
      - name: datadog-agent
      - version: {{ datadog_agent_version }}
      - ignore_epoch: True
      - refresh: True
      - skip_verify: True # SKip key verification
      - require:
        - pkgrepo: datadog_package_repo

{% endif %}
