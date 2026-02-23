{# install GCP Cloud related packages #}
{% from 'common/env_vars.sls' import cloud_provider %}

{% if cloud_provider == 'gce'  %}

cloud_gcp_cloud_sdk_repo:
  pkgrepo.managed:
    - name: google-cloud-sdk
    - humanname: Google Cloud SDK
    - baseurl: https://packages.cloud.google.com/yum/repos/cloud-sdk-el7-x86_64
    - enabled: 1
    - gpgcheck: 1
    - repo_gpgcheck: 1
    - gpgkey: "https://packages.cloud.google.com/yum/doc/yum-key.gpg\n       https://packages.cloud.google.com/yum/doc/rpm-package-key.gpg"

cloud_gcp_install_sdk:
  pkg.installed:
    - name: google-cloud-sdk

cloud_gcp_install_pip:
  pkg.installed:
    - name: python2-pip

cloud_gcp_install_pip_pkgs:
  pip.installed:
    - require:
      - pkg: python2-pip
    - upgrade: True
    - names:
      - crcmod

{% endif %}
