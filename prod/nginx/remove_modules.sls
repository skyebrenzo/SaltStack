{% from 'common/env_vars.sls' import env,stype,pod_defaults,pod_config %}
{% from 'symphony/repos.sls' import services_repo %}

nginx_remove_modules_all_meta:
  pkg.removed:
    - name: nginx-all-modules

nginx_remove_modules_filesystem:
  pkg.removed:
    - name: nginx-filesystem

nginx_remove_modules_nginx_wildcard:
  cmd.run:
    - name: yum erase -y 'nginx-mod-*'

