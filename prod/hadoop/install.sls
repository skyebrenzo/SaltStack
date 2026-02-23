
{% from 'common/env_vars.sls' import pod_defaults,pod_config %}

{% set hadoop_vers = salt['pillar.get'](pod_defaults + ':hadoop_vers', '1:2.6.0-2') -%}
{% set hadoop_vers = salt['pillar.get'](pod_config + ':hadoop_vers', hadoop_vers) -%}

{% set hbase_vers = salt['pillar.get'](pod_defaults + ':hbase_vers', '1:0.98.11-2') -%}
{% set hbase_vers = salt['pillar.get'](pod_config + ':hbase_vers', hbase_vers) -%}

{% set hadoop_user = 'hadoop' %}
{% set hadoop_group = 'hadoop' %}
{% set hbase_user = 'hbase' %}
{% set hbase_group = 'hbase' %}

hadoop_install:
  pkg.installed:
    - name: hadoop
    - fromrepo: symphony_services
    - version: {{ hadoop_vers }}

hbase_install:
  pkg.installed:
    - name: hbase
    - fromrepo: symphony_services
    - version: {{ hbase_vers }}

hbase_install_compression_packages:
  pkg.installed:
    - pkgs:
      - snappy
      - snappy-devel
      - lzo
      - lzo-devel

