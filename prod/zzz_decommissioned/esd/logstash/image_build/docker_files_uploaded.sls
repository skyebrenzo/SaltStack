# State to upload the ES Dashboard docker source files to Artifactory.
#

{%
  from 'esd/logstash/vars.jinja' import
    artifactory_user,
    artifactory_password,
    esd_logstash_version,
    esd_tmp_dir
    with context
%}

include:
  - esd.logstash.image_build.pillars_validated

esd-docker-files-uploaded:
  cmd.run:
    - name: |
        zip -r esd_logstash_build.zip {{esd_tmp_dir}}/logstash/*.yaml {{esd_tmp_dir}}/logstash/Dockerfile
        curl -X PUT --user '{{artifactory_user}}:{{artifactory_password}}' 'https://repo.symphony.com/artifactory/cip-local-dev/com/symphony/esdashboard/{{esd_logstash_version}}/esd_logstash_build.zip' --data-binary @esd_logstash_build.zip
    - require:
      - sls: esd.logstash.image_build.pillars_validated