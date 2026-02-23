{% from 'common/env_vars.sls' import cloud_provider,domain,dns_forwarders with context %}

dns_init_gce_etc_hosts:
  file.managed:
    - name: /etc/hosts
    - source: salt://dns/hosts.jinja
    - user: root
    - group: root
    - mode: 644
    - template: jinja

dns_init_gce_dhclient_conf:
  file.managed:
    - name: /etc/dhclient.conf
    - contents: |
         retry 10;
         supersede domain-name-servers {{ dns_forwarders }};
         supersede domain-name "{{ domain }}";
         append domain-search "{{ domain }}.";
    - mode: 644
    - listen_in:
      - service: dns_init_gce_restart_network
      - service: google-ip-forwarding-daemon

dns_init_gce_restart_network:
  service.running:
    - name: network
    - enable: True
    - restart: True

dns_init_gce_restart_google-ip-forwarding-daemon:
  service.running:
    - name: google-ip-forwarding-daemon
    - enable: True
    - restart: True

