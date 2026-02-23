{% from 'common/env_vars.sls' import env,pod_defaults,pod_config %}

{% set master_type = salt['pillar.get'](pod_defaults + ':salt_minion:master_type', 'str') %}
{% set master_alive_interval = salt['pillar.get'](pod_defaults + ':salt_minion:master_alive_interval', '30') %}
{% set ping_interval = salt['pillar.get'](pod_defaults + ':salt_minion:ping_interval', '5') %}

{% set log_level_console = salt['pillar.get'](pod_defaults + ':salt_minion:log_level_console', 'info') %}
{% set log_level_console = salt['pillar.get'](pod_config + ':salt_minion:log_level_console', log_level_console) %}

{% set log_level_logfile = salt['pillar.get'](pod_defaults + ':salt_minion:log_level_logfile', 'info') %}
{% set log_level_logfile = salt['pillar.get'](pod_config + ':salt_minion:log_level_logfile', log_level_logfile) %}

{% set salt_masters = salt['pillar.get'](pod_defaults + ':salt_masters') %}
{% set salt_masters = salt['pillar.get'](pod_config + ':salt_masters', salt_masters) %}

include:
  - salt_minion.python

salt_minion_config:
  file.managed:
    - name: /etc/salt/minion
    - source: salt://salt_minion/files/minion_config_3000_min.jinja
    - user: root
    - group: root
    - mode: 644
    - backup: bak
    - template: jinja
    - defaults:
        env: {{ env }}
        master_type: {{ master_type }}
        master_alive_interval: {{ master_alive_interval }}
        ping_interval: {{ ping_interval }}
        log_level_console: {{ log_level_console }}
        log_level_logfile: {{ log_level_logfile }}

salt_minion_d_99_master_address:
  file.managed:
    - name: /etc/salt/minion.d/99-master-address.conf
    - source: salt://salt_minion/files/minion_d_99-master-address.jinja
    - user: root
    - group: root
    - mode: 644
    - backup: bak
    - template: jinja
    - defaults:
        salt_masters: {{ salt_masters }}

