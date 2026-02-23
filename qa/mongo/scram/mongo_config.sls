{% from 'common/env_vars.sls' import pod_defaults, pod_name, pod_config, hostname, domain, stype, topology %}

{% set mongo_user = salt['pillar.get'](pod_defaults + ':mongo_user', '') %}
{% set mongo_user = salt['pillar.get'](pod_config   + ':mongo_user', mongo_user) %}

{% set mongo_exe = '/opt/mongo/bin/mongo' %}

{% set mongo_password = salt['pillar.get'](pod_defaults + ':mongo_password', '') %}
{% set mongo_password = salt['pillar.get'](pod_config   + ':mongo_password', mongo_password) %}


{% if stype == 'mongo' or 'mongo' in stype %}

    mongo_conf_backup_for_rollback:
      cmd.run:
        - name: cd /data/mongo/config/; cp -n mongod.conf mongod.conf.bak
        - runas: "mongod"

    {# If a pod is not allinone (this grains value was not used because it's wrong on every pod) #}

{% if topology != 'ca_1x1' %}

    mongo_copy_keyfile:
      file.managed:
        - name: /data/mongo/config/keyfile
        - source: salt://_a_binaries/mongo_auth/{{ pod_name }}/keyfile
        - user: 'mongod'
        - group: 'mongod'
        - mode: 400

    mongo_transfer_clustered_conf_file:
      file.managed:
        - name: /data/mongo/config/mongod.conf
        - source: salt://mongo/files/mongod.conf
        - user: 'mongod'
        - group: 'mongod'
        - mode: 640

{% else %}

    mongo_transfer_conf_file:
      file.managed:
        - name: /data/mongo/config/mongod.conf
        - source: salt://mongo/files/mongod.1x1.conf
        - user: 'mongod'
        - group: 'mongod'
        - mode: 640

{% endif %}

    mongo_transfer_init_script:
      file.managed:
        - name: /opt/mongo/bin/init.sh
        - source: salt://mongo/files/init.sh
        - user: 'mongod'
        - group: 'mongod'
        - mode: 741
        - onlyif: |
            [ "{{ hostname }}.{{ domain }}:27017" == $(/opt/mongo/bin/mongo localhost:27017/maestro --ssl --sslAllowInvalidCertificates --quiet --eval "db.isMaster().primary") ] ||
            [ "{{ hostname }}:27017" == $(/opt/mongo/bin/mongo localhost:27017/maestro --ssl --sslAllowInvalidCertificates --quiet --eval "db.isMaster().primary") ]

    mongo_transfer_users_script:
      file.managed:
        - name: /opt/mongo/bin/users.js
        - source: salt://mongo/files/users.js
        - user: 'mongod'
        - group: 'mongod'
        - mode: 640
        - onlyif: |
            [ "{{ hostname }}.{{ domain }}:27017" == $(/opt/mongo/bin/mongo localhost:27017/maestro --ssl --sslAllowInvalidCertificates --quiet --eval "db.isMaster().primary") ] ||
            [ "{{ hostname }}:27017" == $(/opt/mongo/bin/mongo localhost:27017/maestro --ssl --sslAllowInvalidCertificates --quiet --eval "db.isMaster().primary") ]

    mongo_transfer_roles_script:
      file.managed:
        - name: /opt/mongo/bin/roles.js
        - source: salt://mongo/files/roles.js
        - user: 'mongod'
        - group: 'mongod'
        - mode: 640
        - onlyif: |
            [ "{{ hostname }}.{{ domain }}:27017" == $(/opt/mongo/bin/mongo localhost:27017/maestro --ssl --sslAllowInvalidCertificates --quiet --eval "db.isMaster().primary") ] ||
            [ "{{ hostname }}:27017" == $(/opt/mongo/bin/mongo localhost:27017/maestro --ssl --sslAllowInvalidCertificates --quiet --eval "db.isMaster().primary") ]

    mongo_init_run:
      cmd.run:
        - name: cd /opt/mongo/bin/; ./init.sh '{{ mongo_user }}' '{{ mongo_password }}'
        - runas: 'root'
        - onlyif: |
            [ "{{ hostname }}.{{ domain }}:27017" == $(/opt/mongo/bin/mongo localhost:27017/maestro --ssl --sslAllowInvalidCertificates --quiet --eval "db.isMaster().primary") ] ||
            [ "{{ hostname }}:27017" == $(/opt/mongo/bin/mongo localhost:27017/maestro --ssl --sslAllowInvalidCertificates --quiet --eval "db.isMaster().primary") ]

{% endif %}
