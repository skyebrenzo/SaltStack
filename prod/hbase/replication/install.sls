{% from 'common/env_vars.sls' import env,stype,pod_name %}
{% from 'hadoop/inc.sls' import hbase_replication_enabled %}
{% from 'hbase/replication/inc.sls' import hbase_user,hbase_group,hbase_bin_dir,hbase_install_dir,hbase_shell,
            hbase_replication_peer_zk_quorum,hbase_replication_peer_hdfs_name_node,hbase_replication_peer_id,
            hbase_verify_replication_list,hbase_copy_tables_list,hbase_scan_cached_rows,
            snapshot_suffix %}

hbase_replication_hbase_bin_dir:
  file.directory:
    - name: {{ hbase_bin_dir }}
    - user: {{ hbase_user }}
    - group: {{ hbase_group }}
    - mode: 775
    - makedirs: True

hbase_replication_install_hbase_replication:
  file.managed:
    - name: {{ hbase_bin_dir }}/hbase_replication.sh
    - source: salt://hbase/replication/files/hbase_replication2.sh
    - user: {{ hbase_user }}
    - group: {{ hbase_group }}
    - mode: 755

hbase_replication_install_files_enable_table_replication:
  file.managed:
    - name: {{ hbase_bin_dir }}/enable_table_replication.rb
    - source: salt://hbase/replication/files/enable_table_replication.rb
    - user: {{ hbase_user }}
    - group: {{ hbase_group }}
    - mode: 755

hbase_replication_install_files_disable_table_replication:
  file.managed:
    - name: {{ hbase_bin_dir }}/disable_table_replication.rb
    - source: salt://hbase/replication/files/disable_table_replication.rb
    - user: {{ hbase_user }}
    - group: {{ hbase_group }}
    - mode: 755

hbase_replication_install_files_list_tables:
  file.managed:
    - name: {{ hbase_bin_dir }}/list_tables.rb
    - source: salt://hbase/replication/files/list_tables.rb
    - user: {{ hbase_user }}
    - group: {{ hbase_group }}
    - mode: 755

hbase_replication_install_files_copy_tables:
  file.managed:
    - name: {{ hbase_bin_dir }}/copy_tables.sh
    - source: salt://hbase/replication/files/copy_tables.sh
    - user: {{ hbase_user }}
    - group: {{ hbase_group }}
    - mode: 755
    - template: jinja
    - defaults:
        hbase_shell: {{ hbase_shell }}
        list_tables: {{ hbase_bin_dir }}/list_tables.rb
        max_jobs: 10
        peer_zk_quorum: {{ hbase_replication_peer_zk_quorum }}
        hbase_install_dir: {{ hbase_install_dir }}
        hbase_scanner_cache_size: 100

hbase_replication_install_files_create_snapshots:
  file.managed:
    - name: {{ hbase_bin_dir }}/create_snapshots.rb
    - source: salt://hbase/replication/files/create_snapshots.rb
    - user: {{ hbase_user }}
    - group: {{ hbase_group }}
    - mode: 755
    - template: jinja
    - defaults:
        pod_name: {{ pod_name }}

hbase_replication_install_files_delete_snapshots:
  file.managed:
    - name: {{ hbase_bin_dir }}/delete_snapshots.rb
    - source: salt://hbase/replication/files/delete_snapshots.rb
    - user: {{ hbase_user }}
    - group: {{ hbase_group }}
    - mode: 755

hbase_replication_install_files_export_snapshots:
  file.managed:
    - name: {{ hbase_bin_dir }}/export_snapshots.py
    - source: salt://hbase/replication/files/export_snapshots.py
    - user: {{ hbase_user }}
    - group: {{ hbase_group }}
    - template: jinja
    - mode: 755
    - defaults:
        hbase_replication_peer_hdfs_name_node: {{ hbase_replication_peer_hdfs_name_node }}
        snapshot_suffix: {{ snapshot_suffix }}
        hbase_install_dir: {{ hbase_install_dir }}

hbase_replication_install_files_import_snapshots:
  file.managed:
    - name: {{ hbase_bin_dir }}/import_snapshots.rb
    - source: salt://hbase/replication/files/import_snapshots.rb
    - user: {{ hbase_user }}
    - group: {{ hbase_group }}
    - template: jinja
    - mode: 755
    - defaults:
        snapshot_suffix: {{ snapshot_suffix }}
        hbase_shell: {{ hbase_shell }}
        hbase_bin_dir: = {{ hbase_bin_dir }}

hbase_replication_install_files_clone_snapshot:
  file.managed:
    - name: {{ hbase_bin_dir }}/clone_snapshot.rb
    - source: salt://hbase/replication/files/clone_snapshot.rb
    - user: {{ hbase_user }}
    - group: {{ hbase_group }}
    - template: jinja
    - mode: 755

hbase_replication_install_files_verify_replication:
  file.managed:
    - name: {{ hbase_bin_dir }}/verify_replication.rb
    - source: salt://hbase/replication/files/verify_replication.rb
    - user: {{ hbase_user }}
    - group: {{ hbase_group }}
    - template: jinja
    - mode: 755
    - defaults:
        pod_name: {{ pod_name }}
        hbase_scan_cached_rows: {{ hbase_scan_cached_rows }}
        hbase_replication_peer_id: {{ hbase_replication_peer_id }}
        hbase_verify_replication_list: {{ hbase_verify_replication_list }}

hbase_replication_install_files_copy_tables_ruby_parallelize:
  file.managed:
    - name: {{ hbase_bin_dir }}/copy_tables.rb
    - source: salt://hbase/replication/files/copy_tables.rb
    - user: {{ hbase_user }}
    - group: {{ hbase_group }}
    - template: jinja
    - mode: 755
    - defaults:
        pod_name: {{ pod_name }}
        hbase_replication_peer_id: {{ hbase_replication_peer_id }}
        hbase_replication_peer_zk_quorum: {{ hbase_replication_peer_zk_quorum }}
        hbase_scan_cached_rows: {{ hbase_scan_cached_rows }}

hbase_replication_install_files_add_peer:
  file.managed:
    - name: {{ hbase_bin_dir }}/add_peer.rb
    - source: salt://hbase/replication/files/add_peer.rb
    - user: {{ hbase_user }}
    - group: {{ hbase_group }}
    - template: jinja
    - mode: 755

hbase_replication_install_parallel:
  pkg.installed:
    - name: parallel
    

hbase_replication_install_zkcli:
  pkg.installed:
    - name: zkcli
    - fromrepo: symphony_services
