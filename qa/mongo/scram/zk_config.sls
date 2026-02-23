{% from 'common/env_vars.sls' import pod_defaults, pod_name, pod_config, stype %}

{% set mongo_user = salt['pillar.get'](pod_defaults + ':mongo_user', '') %}
{% set mongo_user = salt['pillar.get'](pod_config   + ':mongo_user', mongo_user) %}

{% set mongo_exe = '/opt/mongo/bin/mongo' %}

{% set mongo_password = salt['pillar.get'](pod_defaults + ':mongo_password', '') %}
{% set mongo_password = salt['pillar.get'](pod_config   + ':mongo_password', mongo_password) %}


{% if stype == 'zookeeper' or 'zookeeper' in stype %}

    zk_create_mongo_auth_type:
      cmd.run:
        - name: echo "create /Symphony/ServiceConfiguration/maestro/mongoAuthType ''" | bash /opt/zookeeper/bin/zkCli.sh
        - onlyif: |
            [ "leader" == $(echo stat | nc localhost 2181 | grep Mode | cut -d " " -f2)  ] ||
            [ "standalone" == $(echo stat | nc localhost 2181 | grep Mode | cut -d " " -f2)  ]

    zk_set_mongo_auth_type:
      cmd.run:
        - name: echo "set /Symphony/ServiceConfiguration/maestro/mongoAuthType SCRAM-SHA-1" | bash /opt/zookeeper/bin/zkCli.sh
        - onlyif: |
            [ "leader" == $(echo stat | nc localhost 2181 | grep Mode | cut -d " " -f2)  ] ||
            [ "standalone" == $(echo stat | nc localhost 2181 | grep Mode | cut -d " " -f2)  ]

    zk_create_mongo_auth_db:
      cmd.run:
        - name: echo "create /Symphony/ServiceConfiguration/maestro/mongoAuthDB ''" | bash /opt/zookeeper/bin/zkCli.sh
        - onlyif: |
            [ "leader" == $(echo stat | nc localhost 2181 | grep Mode | cut -d " " -f2)  ] ||
            [ "standalone" == $(echo stat | nc localhost 2181 | grep Mode | cut -d " " -f2)  ]

    zk_set_mongo_auth_db:
      cmd.run:
        - name: echo "set /Symphony/ServiceConfiguration/maestro/mongoAuthDB admin" | bash /opt/zookeeper/bin/zkCli.sh
        - onlyif: |
            [ "leader" == $(echo stat | nc localhost 2181 | grep Mode | cut -d " " -f2)  ] ||
            [ "standalone" == $(echo stat | nc localhost 2181 | grep Mode | cut -d " " -f2)  ]

    zk_create_mongo_auth_username:
      cmd.run:
        - name: echo "create /Symphony/ServiceConfiguration/maestro/mongoAuthUsername ''" | bash /opt/zookeeper/bin/zkCli.sh
        - onlyif: |
            [ "leader" == $(echo stat | nc localhost 2181 | grep Mode | cut -d " " -f2)  ] ||
            [ "standalone" == $(echo stat | nc localhost 2181 | grep Mode | cut -d " " -f2)  ]

    zk_set_mongo_auth_username:
      cmd.run:
        - name: echo "set /Symphony/ServiceConfiguration/maestro/mongoAuthUsername {{ mongo_user }}" | bash /opt/zookeeper/bin/zkCli.sh
        - onlyif: |
            [ "leader" == $(echo stat | nc localhost 2181 | grep Mode | cut -d " " -f2)  ] ||
            [ "standalone" == $(echo stat | nc localhost 2181 | grep Mode | cut -d " " -f2)  ]

    zk_create_mongo_auth_password:
      cmd.run:
        - name: echo "create /Symphony/ServiceConfiguration/maestro/mongoAuthPassword ''" | bash /opt/zookeeper/bin/zkCli.sh
        - onlyif: |
            [ "leader" == $(echo stat | nc localhost 2181 | grep Mode | cut -d " " -f2)  ] ||
            [ "standalone" == $(echo stat | nc localhost 2181 | grep Mode | cut -d " " -f2)  ]

    zk_set_mongo_auth_password:
      cmd.run:
        - name: echo "set /Symphony/ServiceConfiguration/maestro/mongoAuthPassword '{{ mongo_password }}'" | bash /opt/zookeeper/bin/zkCli.sh
        - onlyif: |
            [ "leader" == $(echo stat | nc localhost 2181 | grep Mode | cut -d " " -f2)  ] ||
            [ "standalone" == $(echo stat | nc localhost 2181 | grep Mode | cut -d " " -f2)  ]

    zk_create_mongo_fallback:
      cmd.run:
        - name: echo "create /Symphony/ServiceConfiguration/maestro/mongoAuthFallback ''" | bash /opt/zookeeper/bin/zkCli.sh
        - onlyif: |
            [ "leader" == $(echo stat | nc localhost 2181 | grep Mode | cut -d " " -f2)  ] ||
            [ "standalone" == $(echo stat | nc localhost 2181 | grep Mode | cut -d " " -f2)  ]

    zk_set_mongo_fallback:
      cmd.run:
        - name: echo "set /Symphony/ServiceConfiguration/maestro/mongoAuthFallback auto" | bash /opt/zookeeper/bin/zkCli.sh
        - onlyif: |
            [ "leader" == $(echo stat | nc localhost 2181 | grep Mode | cut -d " " -f2)  ] ||
            [ "standalone" == $(echo stat | nc localhost 2181 | grep Mode | cut -d " " -f2)  ]

{% endif %}
