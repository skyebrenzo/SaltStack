{% from 'artifactory/files/vars.jinja' import user, group1, group2, group3, group4 with context %}

{{ user }}:
  user.present:
   - fullname: {{ user }}
   - groups: 
     - {{ group1 }}
     - {{ group2 }}
     - {{ group3 }}
     - {{ group4 }}

