artifactory_down:
  cmd.run:
    - name: cd /opt; yum -y install wget; wget https://dl.bintray.com/jfrog/artifactory-pro/org/artifactory/pro/jfrog-artifactory-pro/4.3.2/jfrog-artifactory-pro-4.3.2.zip

artifactory_install:
  cmd.run:
    - name: cd /opt; yum -y install unzip; unzip jfrog-artifactory-pro-4.3.2.zip

artifactory_owner:
  cmd.run:
    - name: chown -R centos:centos /opt/artifactory-pro-4.3.2/

artifactory_rm:
  cmd.run:
    - name: rm -rf /opt/jfrog-artifactory-pro-4.3.2.zip
