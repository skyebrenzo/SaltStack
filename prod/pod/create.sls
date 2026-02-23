{% from 'common/env_vars.sls' import env,stype,os,hostname,domain with context %}

include:
  - pod.keys
  - cloud.aws.providers
  - cloud.aws.profiles
  - cloud.aws.maps

