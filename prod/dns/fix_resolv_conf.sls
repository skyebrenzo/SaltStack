
{% set ip_elements = grains['ec2']['local_ipv4'].split('.') %}
{% set ip_base = ip_elements[:-1]|join('.') %}
{% set nameserver = ip_base + '.2' %}

fix_resolv_test1:
  cmd.run:
    - name: echo {{ ip_elements }}

fix_resolv_test2:
  cmd.run:
    - name: echo {{ nameserver }}

fix_resolv_conf:
  file.managed:
    - name: /etc/resolv.conf
    - contents: |
        search symphony.com ec2.internal amazonaws.com
        nameserver {{ nameserver }}
    - user: root
    - group: root
    - mode: 644

