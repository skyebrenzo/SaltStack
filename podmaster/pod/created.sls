{% from 'pod/common/pod_vars.sls' import pod_logicalName, pod_clientShortName, pod_group, pod_env, pod_type, pod_logicalRegion, pod_instanceIndex, pod_cidr, pod_providerProfile, pod_providerRegion, pod_vanityName %}

Ensure pod "{{ pod_logicalName }}" infra is created:
  salt.state:
    - tgt: stype:salt-master
    - tgt_type: grain
    - sls: pod.infra-created
    - saltenv: podmaster
    - pillar: {'logicalName': '{{ pod_logicalName }}' }
    - concurrent: False

Execute pod_config to "{{ pod_logicalName }}":
  salt.state:
    - tgt: stype:salt-master
    - tgt_type: grain
    - sls: pod.configured
    - saltenv: podmaster
    - pillar: {'logicalName': '{{ pod_logicalName }}' }
    - concurrent: False

Update cryptsetup.sls on /srv/pillar/{{ pod_env }}:
  salt.state:
    - tgt: stype:salt-master
    - tgt_type: grain
    - sls: pod.manage-cryptsetup-pillar
    - saltenv: podmaster
    - pillar: {'logicalName': '{{ pod_logicalName }}' }
    - concurrent: False

Update top.sls on /srv/pillar/{{ pod_env }}:
  salt.state:
    - tgt: stype:salt-master
    - tgt_type: grain
    - sls: pod.manage-top-pillar
    - saltenv: podmaster
    - pillar: {'logicalName': '{{ pod_logicalName }}' }
    - concurrent: False

Create the Soft HSM KeyStore JCK file:
  salt.state:
    - tgt: stype:salt-master
    - tgt_type: grain
    - sls: wenger.hsm
    - saltenv: {{ pod_env }}
    - pillar: {'client_short': '{{ pod_clientShortName }}', 'client_group': '{{ pod_group }}', 'pod_env': '{{ pod_env }}', 'pod_type': '{{ pod_type }}', 'pod_region': '{{ pod_providerRegion }}', 'pod_logical_region': '{{ pod_logicalRegion }}', 'pod_instance': '{{ pod_instanceIndex }}'}
    - concurrent: False
