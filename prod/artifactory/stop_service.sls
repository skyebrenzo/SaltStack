start_service:
   cmd.run:
      - name: "/opt/artifactory/bin/artifactory.sh stop"
      - runas: centos
