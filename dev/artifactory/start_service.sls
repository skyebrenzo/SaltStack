start_service:
   cmd.run:
      - name: /opt/artifactory-pro-4.3.2/bin/artifactory.sh start; sleep 10
      - runas: centos
