hostname_hosts:
  file.managed:
    - name: /etc/hostname
    - user: root
    - group: root
    - mode: 644
    - contents: local002.symphony.com
    - order: 2

etc_hosts:
  file.append:
    - name: /etc/hosts
    - text:
      - 172.28.128.102 local002.symphony.com local002
      - 192.168.128.226 localrepo.symphony.com
    - order: 2

aws_fake_region:
  file.managed:
    - name: /home/vagrant/.aws/config
    - user: vagrant
    - group: vagrant
    - mode: 777
    - makedirs: True
    - contents: "[default]\noutput = json\nregion = us-west-2"
    - order: 2

aws_fake_region_symphony:
  file.managed:
    - name: /home/vagrant/.symphony/symphony.properties
    - user: vagrant
    - group: vagrant
    - mode: 777
    - makedirs: True
    - contents: "aws.region=us-west-2"
    - order: 2

aws_fake_credentials:
  file.managed:
    - name: /home/vagrant/.aws/credentials
    - user: vagrant
    - group: vagrant
    - mode: 777
    - makedirs: True
    - contents: "[default]\naws_access_key_id = accessKeyNotNeeded\naws_secret_access_key = secretAccessKeyNotNeeded"
    - order: 2
