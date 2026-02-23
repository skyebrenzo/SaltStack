{% from 'common/env_vars.sls' import client_short,env,stype,os,hostname,domain,allinone,allinone_ha,
                                     pod_name,pod_eid,pod_defaults,pod_config,zk_quorum,public_pod,java %}
{% from 'elk/env_vars.sls' import elk_url, elk_hosts %}
{% set logstash_version = salt['pillar.get'](pod_defaults + ':logstashv2:version', 'latest') %}

elk_logstash_install:
  pkg.installed:
    - name: logstash
    - version: {{logstash_version}}
    - fromrepo: symphony_services

elk_logstash_force_install:
  pkg.installed:
    - name: logstash
    - version: {{logstash_version}}
    - reinstall: true
    - fromrepo: symphony_services
    - onlyif: 'test ! -e /opt/logstash/Gemfile'

