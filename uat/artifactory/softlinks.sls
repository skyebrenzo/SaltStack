artifactory_data:
  cmd.run:
    - name: sleep 15; mv /opt/artifactory-pro-4.4.3/data /data/artifactory/; ln -s /data/artifactory/data /opt/artifactory-pro-4.4.3/data
