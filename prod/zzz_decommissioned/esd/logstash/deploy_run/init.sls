# This is the ES Dashboard deploy and run state.

include:
  - esd.docker_setup
  - esd.deploy_run.logged_in_registry
  - esd.logstash.deploy_run.docker_images_pulled
  - esd.logstash.deploy_run.docker_images_cleaned
  - esd.logstash.deploy_run.temp_dirs_created
  - esd.logstash.deploy_run.move_files
  - esd.logstash.deploy_run.dynamodb_scan_checked
  - esd.logstash.deploy_run.esd_logstash_stopped
  - esd.logstash.deploy_run.esd_logstash_started
