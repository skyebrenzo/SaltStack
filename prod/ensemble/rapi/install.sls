{% from 'common/env_vars.sls' import env,hostname,domain,stype %}
{% from 'symphony/vers.sls' import dir_rapi_vers %}
{% from 'ensemble/common/env_vars.sls' import dir_rapi_log_level %}

{% set user = pillar['ensemble']['rapi']['user'] %}
{% set group = pillar['ensemble']['rapi']['group'] %}
{% set install_dir = pillar['ensemble']['rapi']['install_dir'] %}
{% set bin_dir = pillar['ensemble']['rapi']['bin_dir'] %}
{% set app_name = pillar['ensemble']['rapi']['app_name'] %}
{% set port = pillar['ensemble']['rapi']['port'] %}
{% set ens_rapi_xmx = pillar['ensemble']['rapi']['ens_rapi_xmx'] %}
{% set ens_rapi_xms = pillar['ensemble']['rapi']['ens_rapi_xms'] %}
{% set app_name =  pillar['ensemble']['rapi']['app_name'] %}
{% set log_dir =  pillar['ensemble']['rapi']['log_dir'] %}
{% set conf_dir =  pillar['ensemble']['rapi']['conf_dir'] %}
{% set fs_file_max = pillar['ensemble']['rapi']['fs_file_max'] %}

{% if stype == 'ensrapi' or 'ensrapi' in stype -%}

ensemble_rapi_group:
  group.present:
    - name: {{ group }}

ensemble_rpai_user:
  user.present:
    - name: {{ user }}
    - shell: /sbin/nologin
    - gid_from_name: True

{% if dir_rapi_vers is not defined or dir_rapi_vers == '' %}

ensemble_rapi_pkg_latest:
  pkg.latest:
    - fromrepo: symphony_dir_{{ env }}
    - pkgs:
      - markit-directory-api
    - listen_in:
      - service: {{ app_name }}

{% else %}

ensemble_rapi_pkg_install:
  pkg.installed:
    - fromrepo: symphony_dir_{{ env }}
    - pkgs:
      - markit-directory-api: {{ dir_rapi_vers }}
    - listen_in:
      - service: {{ app_name }}

{% endif %}

ensemble_rapi_install_dir_perms:
  file.directory:
    - name: {{ install_dir }}
    - user: {{ user }}
    - group: {{ group }}
    - file_mode: 744
    - dir_mode: 755
    - recurse:
      - user
      - group
      - mode


ensemble_rapi_file_manage_directory_api_sh:
  file.managed:
    - name: {{ bin_dir }}/bin/directory-api.sh
    - source: salt://ensemble/rapi/files/directory-api.sh
    - user: {{ user }}
    - group: {{ group }}
    - mode: 744
    - template: jinja
    - defaults:
        port: {{ port }}
    - listen_in:
        - service: {{ app_name }}


ensemble_rapi_log_xml:
  file.managed:
    - name:  {{ conf_dir }}/log4j2.xml
    - source: salt://ensemble/rapi/files/log4j2.xml
    - template: jinja
    - user: {{ user }}
    - group: {{ group }}
    - mode: 740
    - defaults:
        log_dir: {{ log_dir }}
        log_level: {{ dir_rapi_log_level }}
    - listen_in:
        - service: {{ app_name }}

ensemble_rapi_fs_file_max:
  sysctl.present:
    - name: fs.file-max
    - value: {{ fs_file_max }}

{% endif %}