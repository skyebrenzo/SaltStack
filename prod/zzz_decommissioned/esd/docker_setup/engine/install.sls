# State to install the docker engine as officially documented.
#
# It additionally runs the hello-world container to make sure docker-engine is properly working.
#
# Authors:
#   Francisco Portillo < fportillo@daitangroup.com >
esd-docker-setup-engine-installed:
  cmd.run:
    - name: |
        yum -y update --skip-broken
        tee /etc/yum.repos.d/docker.repo <<-'EOF'
        [dockerrepo]
        name=Docker Repository
        baseurl=https://yum.dockerproject.org/repo/main/centos/7/
        enabled=1
        gpgcheck=1
        gpgkey=https://yum.dockerproject.org/gpg
        EOF
        yum -y install docker-engine
        service docker start
        docker run hello-world