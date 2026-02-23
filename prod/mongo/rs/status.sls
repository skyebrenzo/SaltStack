{#
 # Description:
 #   - prints out the current status of the mongo replica set
 #   - can run on any node (primary or secondary)
-#}

{% from 'common/env_vars.sls' import stype %}

{% set mongo_exe = '/opt/mongo/bin/mongo' %}

{% if stype == 'mongo' or 'mongo' in stype %} #{

mongo_rs_freeze:
  cmd.run:
    - name: {{ mongo_exe }} localhost:27017/maestro --ssl --sslAllowInvalidCertificates  --quiet --eval "printjson(rs.status())"

{% endif %}
