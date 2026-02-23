symphony_virtualenv:
  virtualenv.managed:
    - name: /data/utils/symphony_virtualenv
    - system_site_packages: False
    - requirements: salt://scripts/requirements.txt
