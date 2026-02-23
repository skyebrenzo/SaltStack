{#
 # Description:
 #   - freeze this mongo replica node from becoming a primary for 10 mins
-#}

{% from 'common/env_vars.sls' import stype %}

{% set mongo_exe = '/opt/mongo/bin/mongo' %}

{% if stype == 'mongo' or 'mongo' in stype %} #{

mongo_rs_freeze:
  cmd.run:
    - name: {{ mongo_exe }} localhost:27017/maestro --ssl --sslAllowInvalidCertificates  --quiet --eval "printjson(rs.freeze(600))"

{% endif %}
