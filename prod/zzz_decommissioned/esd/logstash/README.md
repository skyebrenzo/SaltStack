This salt state can be run locally using the following command:
The following pillars are mandatory

aws_elasticsearch_endpoint
aws_dynamodb_tblname
aws_dynamodb_tblendpoint
aws_dynamodb_streamendpoint
artifactory_password
docker_user
docker_password
docker_registry
artifactory_user


salt-call --local state.sls esd.logstash.image_build saltenv=deathstar pillar="{'artifactory_password': 'password'....}"
salt-call --local state.sls esd.logstash.deploy_run saltenv=deathstar pillar="{'artifactory_password': 'password', ...}"