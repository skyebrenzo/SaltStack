{% from 'pod/common/pod_vars.sls' import pod_clientShortName, pod_group, pod_env, pod_type, pod_logicalRegion, pod_instanceIndex, pod_cidr, pod_providerProfile, pod_providerRegion, pod_vanityName %}

Run pod.py to create pod:
  cmd.run:
    - name: /data/boto/bin/pod.py create pod --clientShortName {{ pod_clientShortName }} --group {{ pod_group }} --env {{ pod_env }} --type {{ pod_type }} --logicalRegion {{ pod_logicalRegion }} --instanceIndex {{ pod_instanceIndex }} --aws {{ pod_providerProfile }} --cidr {{ pod_cidr }} --region {{ pod_providerRegion }} --vanityName {{ pod_vanityName }}
    - cwd: /data/boto
    - env:
      - SALT_HOME: '/srv'
