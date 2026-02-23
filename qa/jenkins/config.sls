{% set user = 'jenkins'  %}
{% set group = 'jenkins'  %}

jenkins_config_group:
  group.present:
    - name: {{ group }}


jenkins_config_user:
  user.present:
    - name: {{ user }}
    - gid_from_name: True
