
# TODO - pip10 with python for docker
# needs to be refactored
# the python component called docker does not work properly with pip 10 (?)
# https://perzoinc.atlassian.net/browse/ESD-343

docker-common-python-pip:
  pkg.installed:
    - pkgs:
      - python2-pip: 8.1.2-6.el7