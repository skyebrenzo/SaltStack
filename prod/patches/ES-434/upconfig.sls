{% from 'common/env_vars.sls' import old_pod,hostname,domain %}

{% set zk_host = old_pod + '-zookeeper1' + '.' + domain + '/solr' %}
{% set zk_cli = '/data/solr-4.10.2/example/scripts/cloud-scripts/zkcli.sh' %}

ES-434_test2:
  cmd.run:
    - name: echo zk_host is {{ zk_host }}

ES-434_upconfig_socialmessage:
  cmd.run:
    - name: {{ zk_cli }} -cmd upconfig -zkhost {{ zk_host }} -confdir solr/sampleSocialmessage/conf -confname socialmessage
    - cwd: /data
    - user: centos

ES-434_linkconfig_socialmessage:
  cmd.run:
    - name: {{ zk_cli }} -cmd linkconfig -zkhost {{ zk_host }} -collection socialmessage -confname socialmessage
    - cwd: /data
    - user: centos

ES-434_upconfig_directory:
  cmd.run:
    - name: {{ zk_cli }} -cmd upconfig -zkhost {{ zk_host }} -confdir solr/sampleDirectory/conf -confname directory
    - cwd: /data
    - user: centos

ES-434_linkconfig_directory:
  cmd.run:
    - name: {{ zk_cli }} -cmd linkconfig -zkhost {{ zk_host }} -collection directory -confname directory
    - cwd: /data
    - user: centos

ES-434_upconfig_room:
  cmd.run:
    - name: {{ zk_cli }} -cmd upconfig -zkhost {{ zk_host }} -confdir solr/sampleRoom/conf -confname room
    - cwd: /data
    - user: centos

ES-434_linkconfig_room:
  cmd.run:
    - name: {{ zk_cli }} -cmd linkconfig -zkhost {{ zk_host }} -collection room -confname room
    - cwd: /data
    - user: centos
