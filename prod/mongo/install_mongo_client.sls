{% from 'symphony/repos.sls' import services_repo %}

{% if 'mongo_client' in grains['stype'] and 'app' in grains['sroles'] %}

mongo_install_client:
  pkg.installed:
    - name: mongodb-org-shell
    - fromrepo: {{ services_repo }}
    - unless:
      - test -e /opt/mongo/bin/mongo

{# creates sym link from where mongo shell binary is copied /usr/bin/mongo -> /opt/mongo/bin/mongo #}
create_symlink:
  file.symlink:
    - name: /opt/mongo/bin/mongo
    - target: /usr/bin/mongo
    - makedirs: True
    - mode: 751
    - unless:
      - test -e /opt/mongo/bin/mongo

{% endif %}