
The idea is to re-organize our salt states to better reflect how these states are related to each other.

The first step is defining the high level folders.
All states would need to fit into one of these high level folders.

Rule - Lower level states can reference higher level states but they should not reference other, lower level states; this strategy also helps to avoid cyclic references.

Here is a proposal for the highest level directories.

pods
infra
common
utility

All currently known states and any future states we can think of should fit into a sub-directory which lives under one of these higher level directories.

Here is a proposal for the next level down.

pods
    common
    single-tenant-chat  (or better name...)
    multi-tenant        (or bdetter name...)
infra
    network
    services
    security
    monitor
common

Here is a proposal for the next level down, this time showing the env folders:

context
    prod
        pods
            common
            single-tenant-chat
            multi-tenant
        infra
            network
                dns
            services
                dir
                xpod
                consul
            security
            monitor
        common
            java
            ..
        utility
    uat
    stage
    qa
    dev


The salt masters have been modified to include the new context env root folders...

Example: gce-dev-salt1

file_roots:
  base:
    - /srv/salt/base
  dev:
    - /srv/salt/context/dev       <<<--- new contexxt root for dev; has precedence over regular dev
    - /srv/salt/dev
    - /srv/salt/qa
    - /srv/salt/stage
    - /srv/salt/uat
    - /srv/salt/context/prod      <<<--- new context root for prod; has precedence over regular prod
    - /srv/salt/prod
    - /srv/salt/base
    - /data/salt

I haven't added the other context environment folders yet.
