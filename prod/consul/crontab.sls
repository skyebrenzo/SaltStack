{% from 'common/env_vars.sls' import env,stype,repo_base_url,pod_defaults %}

{% set consul_server = '127.0.0.1' %}
{% set consul_addr = consul_server + ':8500' %}
{% set consul_token = salt['pillar.get'](pod_defaults + ':consul_sync_token') %}

consul_unzip:
  archive.extracted:
    - name: /opt/consul/bin
    - source: {{ repo_base_url }}/artifactory/simple/services/consul/consul/0.9.3/consul_0.9.3_linux_amd64.zip
    - source_hash: md5=680cee1f3b28581772141b586cd5ffcd
    - archive_format: zip
    - enforce_toplevel: False
    - if_missing: /opt/consul/bin/consul

consul_backups_dir:
  file.directory:
    - name: /data/backups/consul
    - user: root
    - group: root
    - dir_mode: 755
    - makedirs: True

consul_crontab:
  file.blockreplace:
    - name: /etc/crontab
    - marker_start: "# START managed zone: consul -DO-NOT-EDIT-"
    - marker_end: "# END managed zone: consul --"
    - content: |
        # dump consul every day
        0 2 * * * root /opt/consul/bin/consul kv export -http-addr={{ consul_addr }} -token={{ consul_token }} / > /data/backups/consul/sym-infra-{{ env }}-consul-dump-`date +\%Y-\%m-\%d`.json
        #
        # sync salt pillars to consul
        10 2 * * * root /srv/bin/sync_pillars.py --env {{ env }} --to-consul --consul-server {{ consul_server }} --consul-token {{ consul_token }} > /tmp/sync_pillars.out 2>&1
        #
        # sync micro_services info from consul to salt pillars
        */5 * * * * root /srv/bin/sync_pillars.py --env {{ env }} --micro-services --consul-server {{ consul_server }} --consul-token {{ consul_token }} > /tmp/sync_micro_services.out 2>&1
        #
        # sync soft hsm keystores to consul
        20 2 * * * root /srv/bin/sync_keystores.sh {{ env }} {{ consul_addr }} {{ consul_token }} /data/salt/_a_binaries/hsm all > /tmp/sync_keystores.out 2>&1
    - append_if_not_found: True
    - backup: '.bak'
    - show_changes: True

