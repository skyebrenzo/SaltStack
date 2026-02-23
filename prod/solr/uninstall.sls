{% set user = pillar['solr']['user'] %}
{% set group = pillar['solr']['group'] %}

solr_uninstall:
  pkg.removed:
    - name: solr

# -------------------------------------------------------------------
# Fix the race condition makes group pre-exist, which will block 
# package install completely.
# -------------------------------------------------------------------
remove_solr_user:
  user.absent:
    - name: {{ user }}

remove_solr_group:
  group.absent:
    - name: {{ group }}