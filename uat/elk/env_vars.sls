{% from 'common/env_vars.sls' import pod_config,pod_defaults %}

{% set elastics = ['127.0.0.1'] %}
{% set elastics = salt['pillar.get'](pod_config + ':elastics', elastics) %}
{% set elastics = salt['grains.get']('elastics', elastics) %}
{% set logstash_queues = ["mongo_queue", "xpod_queue", "business_queue", "tomcat_queue", "symmsg_queue", "hbase_queue", "hadoop_queue", "system_queue", "queue"] %}

{% set elk_url = salt['pillar.get'](pod_defaults + ':elk_url', '127.0.0.1') %}
{% set elk_url = salt['pillar.get'](pod_config + ':elk_url', elk_url) %}
{% set elk_hosts = salt['pillar.get'](pod_config + ':services:elasticsearch', elk_url) %}
{% set elk_url = elk_hosts[0] if elk_hosts is not string else elk_hosts %}
