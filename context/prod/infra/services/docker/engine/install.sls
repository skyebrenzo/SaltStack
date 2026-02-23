# ===================================================================================
# State to install the docker engine as officially documented.
#
# Authors:
#   CFabri
#
# yum clean
# yum makecache
#
# old version - do not use this anymore
# yum install --disablerepo="*" --enablerepo="docker_repo_7" docker-engine-17.05.0.ce-1.el7.centos
# yum list available --disablerepo="*" --enablerepo="docker_repo_7"
#
# newer version
# yum list available --disablerepo="*" --enablerepo="docker_ce_stable"
# yum install --disablerepo="*" --enablerepo="docker_ce_stable" docker-ce-18.03.1.ce-1.el7.centos
#
# newer version: 2019
# yum list available --disablerepo="*" --enablerepo="docker_ce_stable"
# yum install --disablerepo="*" --enablerepo="docker_ce_stable" docker-ce-19.03.1-3.el7

# ===================================================================================

# ===================================================================================
# Pull in version
# ===================================================================================
{% from 'infra/common/versions.sls' import centos_version,docker_engine_version,docker_engine_repo_name,docker_package_name %}

infra-services-docker-engine-install-echo-centos-version:
  cmd.run:
    - name: echo 'centos_version' {{ centos_version }}

infra-services-docker-engine-install-echo-engine-version:
  cmd.run:
    - name: echo 'docker_engine_version' {{ docker_engine_version }}

infra-services-docker-engine-install-echo-repo-name:
  cmd.run:
    - name: echo 'docker_engine_version' {{ docker_engine_repo_name }}

# open source repo?
docker-engine-repo:
  pkgrepo.managed:
    - humanname: Docker Repo {{centos_version}}
    - name: docker_repo_{{centos_version}}
    - baseurl: https://yum.dockerproject.org/repo/main/centos/7/
    - dist: precise
    - gpgcheck: 1
    - key_url: https://yum.dockerproject.org/gpg

# official Docker repo from Docker
docker-engine-repo-stable:
  pkgrepo.managed:
    - humanname: Docker CE Stable Centos {{centos_version}}
    - name: docker_ce_stable
    - baseurl: https://download.docker.com/linux/centos/{{centos_version}}/x86_64/stable
    - dist: precise
    - gpgcheck: 1
    - key_url: https://download.docker.com/linux/centos/gpg

docker-engine-upgrade-package:
  pkg.installed:
    - name: {{docker_package_name}}
    - fromrepo: docker_ce_stable
    - version: {{ docker_engine_version}}


#docker-engine-py-uninstall:
#  cmd.run:
#  - name: pip uninstall docker-py

# TODO - fix this uninstall
# required for salt docker module
#docker-engine-py-uninstall:
#  pip.uninstall:
#    - name: docker-py

docker-engine-py-install:
  pip.installed:
    - name: docker

docker-engine-service:
  service.running:
    - name: docker
    - enable: True
    - watch:
      - pkg: {{docker_package_name}}
    - require:
      - pip: docker
