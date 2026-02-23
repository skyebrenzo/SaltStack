start_service:
   cmd.run:
      - name: /opt/artifactory/bin/artifactory.sh start
      - runas: centos
