{% from 'pod/common/pod_vars.sls' import pod_logicalName, pod_env %}

Manage cryptsetup file on /srv/pillar/{{ pod_env }}:
  manage_file.cryptsetup_pillar:
    - name: {{ pod_logicalName }}
    - pillar_dir_path: /srv/pillar
    - pod_env: {{ pod_env }}
