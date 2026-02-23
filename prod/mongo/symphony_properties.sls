/home/centos/.symphony/symphony.properties:
  file.managed:
    - source: salt://mongo/files/symphony.properties
    - mode: 0700
    - user: centos
    - group: centos
    - makedirs: True
    - template: jinja
    - defaults:
        ec2_region: {{ grains['ec2']['region'] }}
