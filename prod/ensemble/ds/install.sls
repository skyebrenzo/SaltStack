{% set user = pillar['ensemble']['ds']['user'] %}
{% set group = pillar['ensemble']['ds']['group'] %}
{% set app_name = pillar['ensemble']['ds']['app_name'] %}
{% set home = pillar['ensemble']['ds']['home'] %}
{% set install_dir = pillar['ensemble']['ds']['install_dir'] %}
{% set backup_dir = pillar['ensemble']['ds']['backup_dir'] %}
{% set bin_dir = pillar['ensemble']['ds']['bin_dir'] %}
{% set ldap_port = pillar['ensemble']['ds']['ldap_port'] %}
{% set base_dn = pillar['ensemble']['ds']['base_dn'] %}
{% set fs_file_max = pillar['ensemble']['ds']['fs_file_max'] %}

ensemble_ds_vm_swappiness:
  sysctl.present:
    - name: vm.swappiness
    - value: 0

ensemble_ds_fs_file_max:
  sysctl.present:
    - name: fs.file-max
    - value: {{ fs_file_max }}

ensemble_ds_depend_package_install:
  pkg.installed:
    - pkgs:
      - sysstat
      - dstat

ensemble_ds_group:
  group.present:
    - name: {{ group }}

ensemble_ds_user:
  user.present:
    - name: {{ user }}
    - shell: /bin/bash
    - gid_from_name: True


ensemble_ds_sudoers:
  file.managed:
    - name: /etc/sudoers.d/91-unboundid-ds
    - source: salt://ensemble/ds/files/sudoers-unboundid-ds
    - mode: 400
    - template: jinja
    - defaults:
        user: {{ user }}
        app_name: {{ app_name }}

ensemble_ds_pkg_install:
  pkg.installed:
    - name: unboundid-ds
    - fromrepo: symphony_services


ensemble_ds_num_file_descriptors:
  file.managed:
    - name: {{ install_dir }}/config/num-file-descriptors
    - source: salt://ensemble/ds/files/num-file-descriptors
    - user: {{ user }}
    - group: {{ group }}
    - mode: 755
    - template: jinja
    - defaults:
        num_file_descriptors: {{ fs_file_max }}


ensemble_ds_install_dir_perms:
  file.directory:
    - name: {{ install_dir }}
    - user: {{ user }}
    - group: {{ group }}
    - file_mode: 744
    - dir_mode: 755
    - makedirs: True
    - recurse:
      - user
      - group
      - mode

ensemble_ds_bin_dir_perms:
  file.directory:
    - name: {{ bin_dir }}
    - user: {{ user }}
    - group: {{ group }}
    - file_mode: 744
    - dir_mode: 755
    - makedirs: True
    - recurse:
      - user
      - group
      - mode

{% for dir in ['config', 'db', 'logs'] %}
ensemble_ds_install_symlink_{{ dir }}:
  file.symlink:
    - name: {{ bin_dir}}/{{ dir }}
    - target: {{ install_dir }}/{{ dir }}
{% endfor %}

ensemble_ds_install_backup_symphony:
  file.managed:
    - name: {{ bin_dir }}/bin/backup_symphony
    - source: salt://ensemble/ds/files/backup_symphony
    - user: {{ user }}
    - group: {{ group }}
    - mode: 755
    - template: jinja
    - defaults:
        backup_dir: {{ backup_dir }}
        bin_dir: {{ bin_dir }}

ensemble_ds_install_cron_backup_symphony_daily:
  cron.present:
    - name: {{ bin_dir }}/bin/backup_symphony daily
    - minute: 0
    - hour: 0
    - user: {{ user }}
    - identifier: backup_symphony_daily

ensemble_ds_systemd_service_definition:
  file.managed:
    - name: /etc/systemd/system/unboundid-ds.service
    - source: salt://ensemble/ds/files/unboundid-ds.service
    - user: root
    - group: root
    - mode: 755
    - template: jinja
  module.run:
    - name: service.systemctl_reload
    - onchanges:
      - file: ensemble_ds_systemd_service_definition

