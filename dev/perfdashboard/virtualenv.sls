python-pip:
  pkg.installed

uwsgi-plugin-python:
  pkg.installed

uwsgi:
  pkg.installed

virtualenvwrapper:
  pip.installed:
    - require:
      - pkg: python-pip
