{% from 'common/env_vars.sls' import ec2_region,env,stype,os,hostname,domain with context %}

{% set pod = salt['grains.get']('pod', '') %}
{% set dns_subnet1 = 'app-' + ec2_region + 'a'%}
{% set dns_subnet2 = 'app-' + ec2_region + 'b'%}

{% set nameserver1 = salt['pillar.get']('podinfo:' + pod + ':SUBNETS:' + dns_subnet1 + ':SUB_CIDR_BASE', '10.0.0')|string + '.250' %}
{% set nameserver2 = salt['pillar.get']('podinfo:' + pod + ':SUBNETS:' + dns_subnet2 + ':SUB_CIDR_BASE', '10.0.1')|string + '.250' %}

{% if grains['stype'] != 'nameserver' %} #{

#-------------------------------------------------------------------------------
# resolv.conf for dns client
#-------------------------------------------------------------------------------
#dns_resolv_conf:
#  file.managed:
#    - name: /etc/resolv.conf
#    - user: centos
#    - group: centos
#    - mode: 644
#    - contents: |
#        search symphony.com
#        nameserver {{ nameserver1 }}
#        nameserver {{ nameserver2 }}
#        nameserver 8.8.8.8

dns_hosts:
  file.managed:
    - name: /etc/hosts
    - source: salt://dns/hosts.jinja
    - user: root
    - group: root
    - mode: 644
    - template: jinja

dns_resolv_conf:
  file.replace:
    - name: /etc/resolv.conf
    - pattern: ^search.*$
    - repl: search symphony.com ec2.internal

{% endif %} #}

