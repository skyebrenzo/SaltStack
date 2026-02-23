# MySQL Community Repos

/etc/yum.repos.d/mysql-community.repo:
  file:
    - managed
    - source: salt://mysql/files/mysql-community.repo
    - user: root
    - group: root
    - mode: 644
    - template: jinja

/etc/yum.repos.d/mysql-community-source.repo:
  file:
    - managed
    - source: salt://mysql/files/mysql-community-source.repo
    - user: root
    - group: root
    - mode: 644
    - template: jinja

/etc/pki/rpm-gpg/RPM-GPG-KEY-mysql:
  file:
    - managed
    - source: salt://mysql/files/RPM-GPG-KEY-mysql
    - user: root
    - group: root
    - mode: 600

