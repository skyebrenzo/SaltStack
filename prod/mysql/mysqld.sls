# MySQL Environment State

# Install mysql from yum
mysqld:
  pkg.installed:
    - pkgs:
      - mysql-community-libs
      - mysql-community-common
      - mysql-community-client
      - mysql-community-release
      - mysql-community-server
      - mysql-community-devel
  service:
    - name: mysqld
    - running

# Copy in the mysql configuration
/etc/my.cnf:
  file:
    - managed
    - source: salt://mysql/files/my.cnf
    - user: root
    - group: root
    - mode: 644
    - template: jinja

