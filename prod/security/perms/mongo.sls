{% from 'common/env_vars.sls' import stype %}

perms_mongo_start:
  cmd.run:
    - name: echo "checking security perms:"" mongo"

{% if stype == 'mongo' or 'mongo' in stype %}

perms_mongo_opt:
  file.directory:
    - name: /opt/mongo
    - user: mongod
    - group: mongod
    - file_mode: 640
    - dir_mode: 750
    - recurse:
      - user
      - group
      - mode

perms_mongo_data:
  file.directory:
    - name: /data/mongo
    - user: mongod
    - group: mongod
    - file_mode: 640
    - dir_mode: 750
    - recurse:
      - user
      - group
      - mode

perms_mongo_opt_exe:
  cmd.run:
    - name: chmod u+x,g+x *
    - cwd: /opt/mongo/bin

{% endif %}
