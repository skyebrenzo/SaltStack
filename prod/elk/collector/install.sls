{% from 'common/env_vars.sls' import client_short,env,stype,os,hostname,domain,allinone,allinone_ha,
                                     pod_name,pod_eid,pod_defaults,pod_config,zk_quorum,public_pod %}
{% from 'elk/env_vars.sls' import elk_url, elk_hosts %}
{% set logstash_version = salt['pillar.get'](pod_defaults + ':logstashv2:version', 'latest') %}

{% if 'curator' in stype %}

elk_collector_install_curator:
  pkg.installed:
    - name: elasticsearch-curator

elk_collector_elk_dump:
  pkg.installed:
    - name: elasticdump

include:
   - elk.collector.curator

{% endif %}

elk_collector_install:
  pkg.installed:
    - name: logstash
    - version: {{logstash_version}}
    - fromrepo: symphony_services

elk_collector_force_install:
  pkg.installed:
    - name: logstash
    - version: {{logstash_version}}
    - reinstall: true
    - fromrepo: symphony_services
    - onlyif: 'test ! -e /opt/logstash/Gemfile'
