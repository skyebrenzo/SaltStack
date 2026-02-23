
{% set license_key =  '7fc784def72b50d2a2831a6af607bbf5539ada09' %}

newrelic-repo:
  pkg.installed:
    - sources:
      - newrelic-repo: https://yum.newrelic.com/pub/newrelic/el5/x86_64/newrelic-repo-5-3.noarch.rpm

install_newrelic_rpm:
  pkg.installed:
    - pkgs:
      - newrelic-sysmond


/etc/newrelic/nrsysmond.cfg:
  file.managed:
    - source: salt://monitor/client/common/files/nrsysmond.cfg
    - template: jinja
    - user: root
    - group: newrelic
    - mode: 0640
    - defaults:
        license_key: {{ license_key }}

newrelic-sysmond:
  service.running:
    - enable: True
    - reload: True
    - watch:
      - pkg: install_newrelic_rpm
      - file: /etc/newrelic/nrsysmond.cfg
