# State to install the docker-compose utility as officially documented.
#
# It additionally runs the docker-compose --version command to make sure docker-compose is properly working.
#
# Authors:
#   Francisco Portillo < fportillo@daitangroup.com >
esd-docker-setup-compose-installed:
  cmd.run:
    - name: |
        curl -L https://github.com/docker/compose/releases/download/1.6.2/docker-compose-`uname -s`-`uname -m` > /usr/bin/docker-compose
        chmod +x /usr/bin/docker-compose
        docker-compose --version