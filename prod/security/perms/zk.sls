{% from 'common/env_vars.sls' import stype %}

perms_zk_start:
  cmd.run:
    - name: echo "checking security perms:"" zookeeper"

{% if stype == 'zookeeper' or 'zookeeper' in stype %}

perms_zk_opt:
  file.directory:
    - name: /opt/zookeeper
    - user: zookeeper
    - group: zookeeper
    - file_mode: 640
    - dir_mode: 750
    - recurse:
      - user
      - group
      - mode

perms_zk_data:
  file.directory:
    - name: /data/zookeeper
    - user: zookeeper
    - group: zookeeper
    - file_mode: 640
    - dir_mode: 750
    - recurse:
      - user
      - group
      - mode

perms_zk_opt_exe:
  cmd.run:
    - name: chmod u+x,g+x *.sh
    - cwd: /opt/zookeeper/bin

{% endif %}
