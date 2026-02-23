{% from 'common/env_vars.sls' import cloud_provider  %}

{% if cloud_provider == 'aws' %}

restore_mtu:
  cmd.run:
    - name: "ip link set dev eth0 mtu 1500"

verify_modification:
  cmd.run:
    - name: "ethtool --driver eth0 | head -1"


{% endif %}  
