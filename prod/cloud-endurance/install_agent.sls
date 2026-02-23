## State to install cloud agent.

{% from 'common/env_vars.sls' import pod_defaults,pod_config %}

{% set licence_key = salt['pillar.get'](pod_defaults + ':cloud_endurance_key', '') %}
{% set licence_key = salt['pillar.get'](pod_config + ':cloud_endurance_key', 'licence_key') %}

/tmp/installer_linux.py:
    file.managed:
    - source: https://console.cloudendure.com/installer_linux.py
    - user: root
    - group: root
    - mode: 0744
    - skip_verify: True

## Run the agent installation with the key from pillar file

run_installer:
    cmd.run:
     - name: python /tmp/installer_linux.py -t {{ licence_key }} --no-prompt
