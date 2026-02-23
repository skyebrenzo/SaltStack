
fix_sfe_public_pod:
  file.replace:
    - name: /data/tomcat/frontend/login/index.html
    - pattern: 'PUBLIC_POD: true'
    - repl: 'PUBLIC_POD: false'

