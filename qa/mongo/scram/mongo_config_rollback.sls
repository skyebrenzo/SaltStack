{% from 'common/env_vars.sls' import pod_defaults, pod_config, stype, hostname, domain, topology %}

{% set mongo_user = salt['pillar.get'](pod_defaults + ':mongo_user', '') %}
{% set mongo_user = salt['pillar.get'](pod_config   + ':mongo_user', mongo_user) %}

{% set mongo_password = salt['pillar.get'](pod_defaults + ':mongo_password', '') %}
{% set mongo_password = salt['pillar.get'](pod_config   + ':mongo_password', mongo_password) %}


{% if stype == 'mongo' or 'mongo' in stype %}

{% if topology != 'ca_1x1' %}

    mongo_remove_keyfile:
      file.absent:
        - name: /data/mongo/config/keyfile

{% endif %}

    mongo_conf_move_for_rollback:
      file.rename:
        - name: /data/mongo/config/mongod.conf
        - source: /data/mongo/config/mongod.conf.bak
        - force: True
        - runas: 'mongod'

    mongo_transfer_rollback_script:
      file.managed:
        - name: /opt/mongo/bin/rollback.sh
        - source: salt://mongo/files/rollback.sh
        - user: 'mongod'
        - group: 'mongod'
        - mode: 741
        - onlyif: |
            [ "{{ hostname }}.{{ domain }}:27017" == $(/opt/mongo/bin/mongo localhost:27017/maestro --ssl --sslAllowInvalidCertificates --username {{ mongo_user }} --password '{{ mongo_password }}' --authenticationDatabase admin --authenticationMechanism SCRAM-SHA-1 --quiet --eval "db.isMaster().primary") ] ||
            [ "{{ hostname }}:27017" == $(/opt/mongo/bin/mongo localhost:27017/maestro --ssl --sslAllowInvalidCertificates --username {{ mongo_user }} --password '{{ mongo_password }}' --authenticationDatabase admin --authenticationMechanism SCRAM-SHA-1 --quiet --eval "db.isMaster().primary") ] ||
            [ -z $(/opt/mongo/bin/mongo localhost:27017/maestro --ssl --sslAllowInvalidCertificates --username {{ mongo_user }} --password '{{ mongo_password }}' --authenticationDatabase admin --authenticationMechanism SCRAM-SHA-1 --quiet --eval "db.isMaster().primary") ]

    mongo_transfer_users_rollback_script:
      file.managed:
        - name: /opt/mongo/bin/users-rollback.js
        - source: salt://mongo/files/users-rollback.js
        - user: 'mongod'
        - group: 'mongod'
        - mode: 640
        - onlyif: |
            [ "{{ hostname }}.{{ domain }}:27017" == $(/opt/mongo/bin/mongo localhost:27017/maestro --ssl --sslAllowInvalidCertificates --username {{ mongo_user }} --password '{{ mongo_password }}' --authenticationDatabase admin --authenticationMechanism SCRAM-SHA-1 --quiet --eval "db.isMaster().primary") ] ||
            [ "{{ hostname }}:27017" == $(/opt/mongo/bin/mongo localhost:27017/maestro --ssl --sslAllowInvalidCertificates --username {{ mongo_user }} --password '{{ mongo_password }}' --authenticationDatabase admin --authenticationMechanism SCRAM-SHA-1 --quiet --eval "db.isMaster().primary") ] ||
            [ -z $(/opt/mongo/bin/mongo localhost:27017/maestro --ssl --sslAllowInvalidCertificates --username {{ mongo_user }} --password '{{ mongo_password }}' --authenticationDatabase admin --authenticationMechanism SCRAM-SHA-1 --quiet --eval "db.isMaster().primary") ]

    mongo_transfer_roles_rollback_script:
      file.managed:
        - name: /opt/mongo/bin/roles-rollback.js
        - source: salt://mongo/files/roles-rollback.js
        - user: 'mongod'
        - group: 'mongod'
        - mode: 640
        - onlyif: |
            [ "{{ hostname }}.{{ domain }}:27017" == $(/opt/mongo/bin/mongo localhost:27017/maestro --ssl --sslAllowInvalidCertificates --username {{ mongo_user }} --password '{{ mongo_password }}' --authenticationDatabase admin --authenticationMechanism SCRAM-SHA-1 --quiet --eval "db.isMaster().primary") ] ||
            [ "{{ hostname }}:27017" == $(/opt/mongo/bin/mongo localhost:27017/maestro --ssl --sslAllowInvalidCertificates --username {{ mongo_user }} --password '{{ mongo_password }}' --authenticationDatabase admin --authenticationMechanism SCRAM-SHA-1 --quiet --eval "db.isMaster().primary") ] ||
            [ -z $(/opt/mongo/bin/mongo localhost:27017/maestro --ssl --sslAllowInvalidCertificates --username {{ mongo_user }} --password '{{ mongo_password }}' --authenticationDatabase admin --authenticationMechanism SCRAM-SHA-1 --quiet --eval "db.isMaster().primary") ]

    mongo_rollback_run:
      cmd.run:
        - name: cd /opt/mongo/bin/; ./rollback.sh '{{ mongo_user }}' '{{ mongo_password }}'
        - runas: 'root'
        - onlyif: |
            [ "{{ hostname }}.{{ domain }}:27017" == $(/opt/mongo/bin/mongo localhost:27017/maestro --ssl --sslAllowInvalidCertificates --username {{ mongo_user }} --password '{{ mongo_password }}' --authenticationDatabase admin --authenticationMechanism SCRAM-SHA-1 --quiet --eval "db.isMaster().primary") ] ||
            [ "{{ hostname }}:27017" == $(/opt/mongo/bin/mongo localhost:27017/maestro --ssl --sslAllowInvalidCertificates --username {{ mongo_user }} --password '{{ mongo_password }}' --authenticationDatabase admin --authenticationMechanism SCRAM-SHA-1 --quiet --eval "db.isMaster().primary") ] ||
            [ -z $(/opt/mongo/bin/mongo localhost:27017/maestro --ssl --sslAllowInvalidCertificates --username {{ mongo_user }} --password '{{ mongo_password }}' --authenticationDatabase admin --authenticationMechanism SCRAM-SHA-1 --quiet --eval "db.isMaster().primary") ]

{% endif %}