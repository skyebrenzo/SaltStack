{% from 'common/env_vars.sls' import pod_defaults, pod_config %}                                                       
                                                                                                                       
{% set solr_vers = salt['pillar.get'](pod_defaults + ':solr_vers', '4.10.2-2') -%}                                     
{% set solr_vers = salt['pillar.get'](pod_config + ':solr_vers', solr_vers) -%}                                        
                                                                                                                       
                                                                                                                       
solr_install:                                                                                                          
  pkg.installed:                                                                                                       
    - name: solr                                                                                                       
    - fromrepo: symphony_services                                                                                      
    - version: {{ solr_vers }} 
