{% set user = pillar['elk']['master']['elasticsearch']['user'] %}
{% set group = pillar['elk']['master']['elasticsearch']['group'] %}

elk_uninstall_elasticsearch:
  pkg.removed:
    - name: elasticsearch

# -------------------------------------------------------------------
# Fix the race condition makes group pre-exist, which will block 
# package install completely.
# -------------------------------------------------------------------
remove_elasticsearch_user:
  user.absent:
    - name: {{ user }}

remove_elasticsearch_group:
  group.absent:
    - name: {{ group }}