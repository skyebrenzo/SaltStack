postfix:
  pkg.installed: []
  service.running:
    - require:
      - pkg: postfix 

