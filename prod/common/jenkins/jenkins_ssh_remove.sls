{% from 'common/env_vars.sls' import env,pod_defaults,pod_config %}

{% set tomcat_user = "tomcat" %}

common_jenkins_ssh_remove_centos:
  ssh_auth.absent:
    - user: centos

common_jenkins_ssh_remove_tomcat:
  ssh_auth.absent:
    - user: {{ tomcat_user }}

