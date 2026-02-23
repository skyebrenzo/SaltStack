{% from 'common/env_vars.sls' import env,stype,os,hostname,domain,pod_config,
                                     pod_region_short,pod_region,pod,repo_base_url,
                                     public_pod,pod_name %}

{% set pod = salt['grains.get']('pod', '') %}
{% set jmeter_server = hostname + '.symphony.com' %}

{% set user = salt['pillar.get']('jmeter:user', 'jmeter') %}
{% set group = salt['pillar.get']('jmeter:group', 'jmeter') %}

{% set min_heap_size = '-Xms' + salt['pillar.get'](pod_name + ':min_heap_size:jmeter', '4096') + 'm' %}
{% set max_heap_size = '-Xmx' + salt['pillar.get'](pod_name + ':max_heap_size:jmeter', '4096') + 'm' %}

# TODO nothing for the moment -- we have a 4096 already in the rpm. We could make it configurable later. Since this has to run on powerful machines always.
