{% from 'common/env_vars.sls' import env,pod_region,pod_defaults,pod_config,hostname,domain %}

{% set hazelcasts = ['127.0.0.1'] %}
{% set hazelcasts = salt['pillar.get'](pod_defaults + ':hazelcasts', hazelcasts ) %}
{% set hazelcasts = salt['pillar.get'](pod_config  + ':hazelcasts', hazelcasts ) %}
{% set hazelcasts = salt['grains.get']('hazelcasts', hazelcasts) %}
{% if hazelcasts is not defined or not hazelcasts %}
{% set hazelcasts = ['127.0.0.1'] %}
{% endif %}

{% set hazelcast_xml_files = ['hazelcast-tcp.xml','hazelcast-tcp-client.xml','hazelcast-aws.xml','hazelcast-aws-client.xml',
      'hazelcast-license.xml','hazelcast-license-client.xml','hazelcast-server-config.xml','hazelcast-client-config.xml','hazelcast-map-config.xml'] %}

{% set hazelcast_license_key = salt['pillar.get'](pod_defaults + ':hazelcast_license_key', '') %}
{% set hazelcast_license_key = salt['pillar.get'](pod_config  + ':hazelcast_license_key', hazelcast_license_key) %}
{% set hazelcast_license_key = salt['grains.get']('hazelcast_license_key', hazelcast_license_key) %}
