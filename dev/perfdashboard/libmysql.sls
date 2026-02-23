server_pkgs:
  pkg:
    - installed
    - pkgs:
      - python-devel
      - gcc
    - refresh: True

mysql_python_pkgs:
  pkg.installed:
    - pkgs:
      - mysql-community-devel
      - mysql-community-client
      - MySQL-python
    - require:
      - pkg: server_pkgs
