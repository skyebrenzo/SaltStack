{% from 'common/env_vars.sls' import pod_defaults, pod_config %}                                                       
                                                                                                                       
{% set solr_vers = salt['pillar.get'](pod_defaults + ':solr_vers', '4.10.2-2') -%}                                     
{% set solr_vers = salt['pillar.get'](pod_config + ':solr_vers', solr_vers) -%}                                        


include:
  - solr.install
  - solr.config
{% if solr_vers == "6.6.4-2" %}
  - solr.restart
{% endif %}
  - solr.config_schema
  - solr.config_zk
  - solr.start