{#
 # Description:
 #   - tells this node to step down as a mongo primary
 #   - no harm if this node is already not a primary
-#}

{% from 'common/env_vars.sls' import stype %}

{% set mongo_exe = '/opt/mongo/bin/mongo' %}

{% if stype == 'mongo' or 'mongo' in stype %} #{

mongo_rs_step_down:
  cmd.run:
    - name: |
            {{ mongo_exe }} localhost:27017/maestro --ssl --sslAllowInvalidCertificates  --quiet --eval "printjson(rs.stepDown())";
            echo "Note:"" failed message is OK as mongo client reconnects..."

{% endif %}
