{% from 'common/env_vars.sls' import ec2_region,env,stype,os,hostname,domain with context %}

{% if grains['stype'] != 'nameserver' %}
dns_hosts:
  file.managed:
    - name: /etc/hosts
    - source: salt://dns/hosts.jinja
    - user: root
    - group: root
    - mode: 644
    - template: jinja

dns_dhclient_conf:
  file.managed:
    - name: /etc/dhcp/dhclient.conf
    - contents: |
         timeout 300;
         retry 60;
         supersede domain-name "{{ domain }}";
         append domain-search "{{ domain }}";
         append domain-search "ec2.internal";
    - mode: 644
{% endif %}

