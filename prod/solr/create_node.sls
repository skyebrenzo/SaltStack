{% from 'common/env_vars.sls' import zk_quorum %}

pod_boot_zk:
  cmd.run:
    - name: cat /data/bin/boot_zk.js | /opt/zookeeper/bin/zkCli.sh -server {{ zk_quorum }}