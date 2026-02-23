{% set user = 'tomcat' %}
{% set group = 'tomcat' %}

tomcat_uninstall:
  pkg.removed:
    - name: tomcat

# -------------------------------------------------------------------
# Fix the race condition makes group pre-exist, which will block 
# package install completely.
# -------------------------------------------------------------------
remove_tomcat_user:
  user.absent:
    - name: {{ user }}

remove_tomcat_group:
  group.absent:
    - name: {{ group }}