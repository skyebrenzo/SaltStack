{% from 'common/env_vars.sls' import stype %}

{% if stype == 'mongo' or 'mongo' in stype %}

include:
  - mongo.install
  - mongo.config
  - security.perms.mongo
  - mongo.start
  - mongo.mongo_crontab

{% endif %}

