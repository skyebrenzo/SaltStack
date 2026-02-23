{% from 'common/env_vars.sls' import cloud_provider, pod_region %}

{% if cloud_provider == 'gce' %}

{% elif pod_region == 'eu-west-3' or pod_region == 'ap-southeast-1' or pod_region == 'ap-east-1' %}

{% else %}

inspector_dir:
  file.directory:
    - name: /opt/awsinspector
    - dir_mode: 755

download_agent:
  cmd.run:
    - name: 'curl -O https://inspector-agent.amazonaws.com/linux/latest/install'
    - cwd: /opt/awsinspector

install_agent:
  cmd.run:
    - name: 'bash install'
    - cwd: /opt/awsinspector

agent_start:
  service.running:
    - name: awsagent

{% endif %}
