{% from 'common/env_vars.sls' import pod_config,env,stype,hostname,domain,user,zk_quorum %}

{% set wenger_dir = '/data/utils' %}

import_agent_certs:
  cmd.run:
  - name: ./data/utils/sbin/wenger.sh cert-auth -keystore /data/agent/certs/int-cert.pem -storepass changeit -storetype pem
  - cwd: /
  - user: {{ user }}
  - env:
    - ZKADDRESS: {{ zk_quorum }}
    - KEYSTORE: {{ wenger_dir }}/certs/tomcat.keystore
    - TRUSTSTORE: {{ wenger_dir }}/certs/tomcat.keystore
