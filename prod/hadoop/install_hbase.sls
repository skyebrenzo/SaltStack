
{% set hadoop_user = 'hadoop' %}
{% set hadoop_group = 'hadoop' %}
{% set hbase_user = 'hbase' %}
{% set hbase_group = 'hbase' %}

hbase_install:
  pkg.installed:
    - name: hbase
    - fromrepo: symphony_services

