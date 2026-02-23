{% from 'common/env_vars.sls' import env, pod_name %}

include:
  - security.perms.umask
  - security.perms.zk
  - security.perms.mongo
  - security.perms.kafka
  - security.perms.sftp
  - security.perms.logstash

