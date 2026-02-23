{# install AWS Cloud related packages #}
{% from 'common/env_vars.sls' import cloud_provider %}

{% if cloud_provider == 'aws'  %}

cloud_aws_install_pip:
  pkg.installed:
    - name: python2-pip

cloud_aws_install_pip_pkgs:
  pip.installed:
    - require:
      - pkg: python2-pip
    - upgrade: True
    - names:
      - awscli

{% endif %}
