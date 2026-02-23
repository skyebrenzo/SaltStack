{% set user = pillar['elk']['master']['kibana']['user'] %}
{% set group = pillar['elk']['master']['kibana']['group'] %}

kibana_uninstall:
  pkg.removed:
    - name: kibana

# -------------------------------------------------------------------
# Fix the race condition makes group pre-exist, which will block 
# package install completely.
# -------------------------------------------------------------------
remove_kibana_user:
  user.absent:
    - name: {{ user }}

remove_kibana_group:
  group.absent:
    - name: {{ group }}