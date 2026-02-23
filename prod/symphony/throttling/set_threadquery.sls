{#
  Description:
    - this state sets SBE throttling values in zookeeper
    - throttling values are dynamically read by SBE (within mins)
    - there are several SBE endpoints that support throlling:
    - (e.g. account, threadquery, dataquery, filterquery, etc.)
    - set desired values in pillars before running this state
    - this state creates the znodes: there should be no issues if znodes already exist
#}

{% from 'common/env_vars.sls' import env,stype,pod_defaults,pod_config,zk_quorum %}

{% set endpoint_path = "/Symphony/ServiceConfiguration/threadquery" %}

{% set threadquery_scale_down_latency = salt['pillar.get'](pod_defaults + ':sbe_endpoint_throttling:threadquery:scale_down_latency', '1000') %}
{% set threadquery_scale_down_latency = salt['pillar.get'](pod_config + ':sbe_endpoint_throttling:threadquery:scale_down_latency', threadquery_scale_down_latency) %}

{% set threadquery_min_permits = salt['pillar.get'](pod_defaults + ':sbe_endpoint_throttling:threadquery:min_permits', '3') %}
{% set threadquery_min_permits = salt['pillar.get'](pod_config + ':sbe_endpoint_throttling:threadquery:min_permits', threadquery_min_permits) %}

{% set threadquery_max_permits = salt['pillar.get'](pod_defaults + ':sbe_endpoint_throttling:threadquery:max_permits', '100') %}
{% set threadquery_max_permits = salt['pillar.get'](pod_config + ':sbe_endpoint_throttling:threadquery:max_permits', threadquery_max_permits) %}


{% set zk_boot = salt['grains.get']('zk_boot', False) %}
{% if zk_boot == True %}

set_throttle_tq_create:
  cmd.run:
    - name: echo "create {{ endpoint_path }} ''" | /opt/zookeeper/bin/zkCli.sh -server {{ zk_quorum }}


set_throttle_tq_scale_down_latency_create:
  cmd.run:
    - name: echo "create {{ endpoint_path }}/scaleDownLatencyMillis ''" | /opt/zookeeper/bin/zkCli.sh -server {{ zk_quorum }}

set_throttle_tq_scale_down_latency_set:
  cmd.run:
    - name: echo "set {{ endpoint_path }}/scaleDownLatencyMillis '{{ threadquery_scale_down_latency }}'" | /opt/zookeeper/bin/zkCli.sh -server {{ zk_quorum }}

set_throttle_tq_scale_down_latency_get:
  cmd.run:
    - name: echo "get {{ endpoint_path }}/scaleDownLatencyMillis" | /opt/zookeeper/bin/zkCli.sh -server {{ zk_quorum }}


set_throttle_tq_min_permits_create:
  cmd.run:
    - name: echo "create {{ endpoint_path }}/minPermits ''" | /opt/zookeeper/bin/zkCli.sh -server {{ zk_quorum }}

set_throttle_tq_min_permits_set:
  cmd.run:
    - name: echo "set {{ endpoint_path }}/minPermits '{{ threadquery_min_permits }}'" | /opt/zookeeper/bin/zkCli.sh -server {{ zk_quorum }}

set_throttle_tq_min_permits_get:
  cmd.run:
    - name: echo "get {{ endpoint_path }}/minPermits" | /opt/zookeeper/bin/zkCli.sh -server {{ zk_quorum }}


set_throttle_tq_max_permits_create:
  cmd.run:
    - name: echo "create {{ endpoint_path }}/maxPermits ''" | /opt/zookeeper/bin/zkCli.sh -server {{ zk_quorum }}

set_throttle_tq_max_permits_set:
  cmd.run:
    - name: echo "set {{ endpoint_path }}/maxPermits '{{ threadquery_max_permits }}'" | /opt/zookeeper/bin/zkCli.sh -server {{ zk_quorum }}

set_throttle_tq_max_permits_get:
  cmd.run:
    - name: echo "get {{ endpoint_path }}/maxPermits" | /opt/zookeeper/bin/zkCli.sh -server {{ zk_quorum }}

{% endif %}

