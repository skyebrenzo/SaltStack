{% from 'common/env_vars.sls' import pdns_sync_vers %}
# PDNS Environment State

# Install PDNS from yum
pdns:
  pkg.installed:
    - pkgs:
      - pdns: 3.4.11
      - pdns-backend-mydns: 3.4.11
      - pdns-backend-mysql: 3.4.11
      - pdns-tools: 3.4.11
      - symphony-es-dns-sync: {{pdns_sync_vers}}

# powerdns config file
/etc/pdns/pdns.conf:
  file:
    - managed
    - source: salt://powerdns/files/pdns.conf
    - user: root
    - group: root
    - mode: 661
    - template: jinja

# symphony initial zone definition
/etc/pdns/symphony.json:
  file:
    - managed
    - source: salt://powerdns/files/symphony.json
    - user: root
    - group: root
    - mode: 644
    - template: jinja

# symphony initial zone definition
/etc/pdns/create_db.sql:
  file:
    - managed
    - source: salt://powerdns/files/create_db.sql
    - user: root
    - group: root
    - mode: 644
    - template: jinja

# dns-sync credentials file
/etc/dns-sync.cfg:
  file:
    - managed
    - source: salt://powerdns/files/dns-sync.cfg
    - user: root
    - group: root
    - mode: 711
    - template: jinja
