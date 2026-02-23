{% set zk_user = salt['pillar.get']('zk:user', 'zookeeper') %}
{% set zk_group = salt['pillar.get']('zk:group', 'zookeeper') %}

zookeeper_uninstall:
  pkg.removed:
    - name: zookeeper

# -------------------------------------------------------------------
# Fix the race condition makes group pre-exist, which will block 
# package install completely.
# -------------------------------------------------------------------
remove_zookeeper_user:
  user.absent:
    - name: {{ zk_user }}

remove_zookeeper_group:
  group.absent:
    - name: {{ zk_group }}