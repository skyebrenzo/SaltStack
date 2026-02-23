{% from 'common/env_vars.sls' import stype, hostname -%}
{% if stype == 'monitor-server' or 'monitor-server' in stype -%}
redis:
  pkg.installed:
  - pkgs:
    - redis: 3.2.3-1.el7
  service.running:
    - enable: True
{%  endif -%}
