{% from 'common/env_vars.sls' import env,hostname,domain,stype %}
{% from 'symphony/vers.sls' import dir_util_vers %}
{% from 'ensemble/common/env_vars.sls' import dir_root_pw %}

{% set user = pillar['ensemble']['ds']['user'] %}
{% set group = pillar['ensemble']['ds']['group'] %}
{% set install_dir =  pillar['ensemble']['ds']['install_dir'] %}
{% set bin_dir =  pillar['ensemble']['ds']['bin_dir'] %}
{% set app_name =  pillar['ensemble']['ds']['app_name'] %}
{% set backup_dir_baseline = pillar['ensemble']['ds']['backup_dir_baseline'] %}

{% set ds_util_script = install_dir + '/utils/UnboundID/DS/datastore-utils-for-init-ds.sh' %}

{% if stype == 'ensds' or 'ensds' in stype %}

ensemble_ds_update_create_backup_dir_baseline:
  file.directory:
    - name: {{ backup_dir_baseline }}/
    - user: {{ user }}
    - group: {{ group }}
    - mode: 755
    - makedirs: True

ensemble_ds_update_unzip_baseline:
  archive.extracted:
    - name: {{ backup_dir_baseline }}
    - source: salt://_a_binaries/ensemble/ds-backup-symphony-reset.zip
    - source_hash: 3a98d812a4d5e7d22a063f3b2a4514f3
    - archive_format: zip
    - archive_user: {{ user }}
    - if_missing: {{ backup_dir_baseline }}/userRoot-backup-symphony-reset
    - enforce_toplevel: False

ensemble_ds_backup_before_update:
  cmd.run:
    - name: {{ bin_dir }}/bin/backup_symphony update
    - runas: {{ user }}

{% if dir_util_vers is not defined or dir_util_vers == '' %}

ensemble_ds_update_pkg_latest:
  pkg.latest:
    - fromrepo: symphony_dir_{{ env }}
    - pkgs:
      - symphony-directory-utils

{% else %}

ensemble_ds_update_pkg_install:
  pkg.installed:
    - fromrepo: symphony_dir_{{ env }}
    - pkgs:
      - symphony-directory-utils: {{ dir_util_vers }}

{% endif %}


ensemble_ds_update_sed_unbounded_base_dir:
  cmd.run:
    - name: sed -ri 's^UNBOUNDID_BASE_DIR=.*^UNBOUNDID_BASE_DIR={{ bin_dir }}^' {{ ds_util_script }}
    - runas: {{ user }}
    - unless: grep 'UNBOUNDID_BASE_DIR={{ bin_dir }}' {{ ds_util_script }}

ensemble_ds_update_sed_ldap_pass:
  cmd.run:
    - name: sed -ri 's^LDAP_PASS=.*^LDAP_PASS={{ dir_root_pw }}^' {{ ds_util_script }}
    - runas: {{ user }}
    - unless: grep 'LDAP_PASS={{ dir_root_pw }}' {{ ds_util_script }}

ensemble_ds_update_sed_baseline_backup:
  cmd.run:
    - name: sed -ri 's^BASELINE_BACKUP=.*^BASELINE_BACKUP={{ backup_dir_baseline }}^' {{ ds_util_script }}
    - runas: {{ user }}
    - unless: grep 'BASELINE_BACKUP={{ backup_dir_baseline }}' {{ ds_util_script }}

ensemble_ds_update_init_ds_run:
  cmd.run:
    - name: /bin/bash -o pipefail -c './init-ds.sh {{ saltenv }} 2>&1 | tee init-ds.log'
    - runas: {{ user }}
    - cwd: {{ install_dir }}/utils/UnboundID/DS/
    - env:
      - TERM: 'vt100'
    - require:
      - cmd: ensemble_ds_backup_before_update

{% endif %}
