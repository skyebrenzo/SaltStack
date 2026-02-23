{% from 'pod/common/pod_vars.sls' import pod_env, pod_providerRegion, pod_logicalName %}

Run pod_config.py to update {{ pod_logicalName }}.sls file:
  cmd.run:
    - name: /srv/bin/pod_config.py --region {{ pod_providerRegion }} --pod {{ pod_logicalName }} --config /srv/pillar/{{ pod_env }}/pods/{{ pod_logicalName }}.sls
    - cwd: /srv
