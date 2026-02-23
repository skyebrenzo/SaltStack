{% from 'symphony/repos.sls' import webapps_repo %}

xpod_remove_xpod:
  pkg.removed:
    - fromrepo: {{ webapps_repo }}
    - pkgs:
      - symphony-xpod

