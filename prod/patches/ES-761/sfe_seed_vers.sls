
ES-761_sfe_seed_vers:
  file.managed:
    - name: /data/tomcat/frontend/client/version.json
    - source: salt://patches/ES-761/version.json
    - user: tomcat
    - group: tomcat
    - mode: 664

