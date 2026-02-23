{% from 'monitor/common/inc.sls' import sensu_enable -%}
{% if sensu_enable %}
{% set oss = salt['grains.get']('os') -%}
{%  if oss == 'CentOS' or  'CentOS' in oss -%}
sensu-package-prerequisites:
  pkg.installed:
    - refresh: True
    - pkgs:
      - redhat-lsb: 4.1-27.el7.centos.1

sensu-package:
  pkg.installed:
    - require:
      - pkg: sensu-package-prerequisites
    - fromrepo: symphony_services
    - pkgs:
      - redhat-lsb: 4.1-27.el7.centos.1
      - sensu: 1:1.2.0-1.el7
    - listen_in:
      - service: sensu-client

symphony-es-pod-diagnostics:
   pkg.installed:
    - pkgs:
      - symphony-es-pod-diagnostics: 0.1.25-111
    - ignore_epoch: True

/etc/default/sensu:
  file.managed:
    - source: salt://monitor/common/files/etc-default-sensu
    - user: root
    - group: root
    - mode: 0644
    - force: true
    - require:
      - pkg: sensu-package
    - listen_in:
      - service: sensu-client

/data/sensu/log:
  file.directory:
    - makedirs: True
    - user: sensu
    - group: sensu
    - recurse:
      - user
      - group

/opt/sensu:
  file.directory:
    - user: sensu
    - group: sensu
    - recurse:
      - user
      - group

/opt/sensu/util:
  file.directory:
    - user: sensu
    - group: sensu
    - recurse:
      - user
      - group

/opt/sensu/util/enable_checks_after_upgrade.sh:
  file.managed:
    - source: salt://monitor/client/sensu/files/enable_checks_after_upgrade.sh
    - user: root
    - group: root
    - mode: 0744
    - force: true

/opt/sensu/util/disable_checks_after_upgrade.sh:
  file.managed:
    - source: salt://monitor/client/sensu/files/disable_checks_after_upgrade.sh
    - user: root
    - group: root
    - mode: 0744
    - force: true

/opt/sensu/util/sensu_subscribe.py:
  file.managed:
    - source: salt://monitor/client/sensu/files/sensu_subscribe.py
    - user: root
    - group: root
    - mode: 0644
    - force: true

include:
  - monitor.client.sensu.gems
{%  endif -%}
{% endif %}
