{% from 'elk/filebeat/inc.sls' import filebeat_version %}

elk_filebeat_install:
  pkg.installed:
    - name: filebeat
    - version: {{filebeat_version}}
    - fromrepo: symphony_services
