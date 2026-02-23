postfix:
  pkg.installed: []
  service.running:
    - enable: false
    - require:
      - pkg: postfix
