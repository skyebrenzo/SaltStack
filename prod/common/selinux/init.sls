{% from 'common/env_vars.sls' import os with context %}

{% if os == 'CentOS' %}
selinux_disable:
  file.replace:
    - name: /etc/selinux/config
    - pattern: 'enforcing|permissive'
    - repl:  'disabled'

selinux_reload:
  cmd.run:
    - name: 'setenforce 0'
    - onlyif: sestatus | grep "Current mode" | grep "permissive\|enforcing"
{% endif %}


