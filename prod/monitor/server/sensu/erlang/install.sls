{% from 'common/env_vars.sls' import stype -%}
{% if stype == 'monitor-server' or 'monitor-server' in stype -%}
install_erlang:
  pkg.installed:
  - fromrepo: symphony_services
  - pkgs:
    - erlang: 19.3.2-1.el7.centos
{%  endif -%}

