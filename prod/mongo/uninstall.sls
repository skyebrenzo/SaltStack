{% set user = pillar['mongo']['user'] %}
{% set group = pillar['mongo']['group'] %}

mongo_uninstall:
  pkg.removed:
    - name: mongo

# -------------------------------------------------------------------
# Fix the race condition makes group pre-exist, which will block 
# package install completely.
# -------------------------------------------------------------------
remove_mongo_user:
  user.absent:
    - name: {{ user }}

remove_mongo_group:
  group.absent:
    - name: {{ group }}