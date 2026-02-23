{% from 'common/env_vars.sls' import env,pod_region,pod_defaults,pod_config,hostname,domain %}

common_clean_log:
  file.managed:
    - name: /data/bin/clean_log.sh
    - source: salt://bin/clean_log.sh
    - mode: 755
    - user: centos
    - group: centos

