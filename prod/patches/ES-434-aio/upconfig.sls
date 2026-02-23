{% from 'common/env_vars.sls' import old_pod,env,hostname,domain,short_region %}

{% set zk_host_xxx = old_pod + '-zookeeper1' + '.' + domain + '/solr' %}
{% set zk_host = old_pod + '-' + env + '-' + short_region + '-' + 'aha1' + '.' + domain + '/solr' %}
{% set zk_cli_xxx = '/data/solr-4.10.2/example/scripts/cloud-scripts/zkcli.sh' %}
{% set zk_cli = '/opt/solr/scripts/cloud-scripts/zkcli.sh' %}

ES-434_test1:
  cmd.run:
    - name: echo old_pod is {{ old_pod }}

ES-434_test2:
  cmd.run:
    - name: echo zk_host is {{ zk_host }}

ES-434_upconfig_socialmessage:
  cmd.run:
    - name: {{ zk_cli }} -cmd upconfig -zkhost {{ zk_host }} -confdir solr/collections/socialmessage/conf -confname socialmessage
    - cwd: /data
    - user: centos

ES-434_linkconfig_socialmessage:
  cmd.run:
    - name: {{ zk_cli }} -cmd linkconfig -zkhost {{ zk_host }} -collection socialmessage -confname socialmessage
    - cwd: /data
    - user: centos

ES-434_upconfig_directory:
  cmd.run:
    - name: {{ zk_cli }} -cmd upconfig -zkhost {{ zk_host }} -confdir solr/collections/directory/conf -confname directory
    - cwd: /data
    - user: centos

ES-434_linkconfig_directory:
  cmd.run:
    - name: {{ zk_cli }} -cmd linkconfig -zkhost {{ zk_host }} -collection directory -confname directory
    - cwd: /data
    - user: centos

ES-434_upconfig_room:
  cmd.run:
    - name: {{ zk_cli }} -cmd upconfig -zkhost {{ zk_host }} -confdir solr/collections/room/conf -confname room
    - cwd: /data
    - user: centos

ES-434_linkconfig_room:
  cmd.run:
    - name: {{ zk_cli }} -cmd linkconfig -zkhost {{ zk_host }} -collection room -confname room
    - cwd: /data
    - user: centos

