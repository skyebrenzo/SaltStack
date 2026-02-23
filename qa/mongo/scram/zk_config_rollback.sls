{% from 'common/env_vars.sls' import stype %}


{% if stype == 'zookeeper' or 'zookeeper' in stype %}

    zk_set_mongo_auth_type:
      cmd.run:
        - name: echo "set /Symphony/ServiceConfiguration/maestro/mongoAuthType none" | bash /opt/zookeeper/bin/zkCli.sh
        - onlyif: |
            [ "leader" == $(echo stat | nc localhost 2181 | grep Mode | cut -d " " -f2)  ] ||
            [ "standalone" == $(echo stat | nc localhost 2181 | grep Mode | cut -d " " -f2)  ]

    zk_set_mongo_auth_password:
      cmd.run:
        - name: echo "set /Symphony/ServiceConfiguration/maestro/mongoAuthUsername ''" | bash /opt/zookeeper/bin/zkCli.sh
        - onlyif: |
            [ "leader" == $(echo stat | nc localhost 2181 | grep Mode | cut -d " " -f2)  ] ||
            [ "standalone" == $(echo stat | nc localhost 2181 | grep Mode | cut -d " " -f2)  ]

    zk_set_mongo_auth_username:
      cmd.run:
        - name: echo "set /Symphony/ServiceConfiguration/maestro/mongoAuthPassword ''" | bash /opt/zookeeper/bin/zkCli.sh
        - onlyif: |
            [ "leader" == $(echo stat | nc localhost 2181 | grep Mode | cut -d " " -f2)  ] ||
            [ "standalone" == $(echo stat | nc localhost 2181 | grep Mode | cut -d " " -f2)  ]

{% endif %}