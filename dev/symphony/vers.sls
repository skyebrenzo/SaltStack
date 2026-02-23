{% from 'common/env_vars.sls' import env,pod_defaults,pod_config,manifest %}

{#----------------------------------------------------------------------------#}
{# first precedence: get symphony versions from command line #}
{#----------------------------------------------------------------------------#}
{% set sbe_install_latest = salt['pillar.get']('sbe_install_latest') %}
{% set sfe_install_latest = salt['pillar.get']('sfe_install_latest') %}

{% set sbe_vers = salt['pillar.get']('sbe_vers') %}

{% set sfe_admin_vers = salt['pillar.get']('sfe_admin_vers') %}
{% set sfe_login_vers = salt['pillar.get']('sfe_login_vers') %}
{% set sfe_client_vers = salt['pillar.get']('sfe_client_vers') %}
{% set sfe_embedded_vers = salt['pillar.get']('sfe_embedded_vers') %}
{% set sfe_popout_vers = salt['pillar.get']('sfe_popout_vers') %}

{% set dir_util_vers = salt['pillar.get']('dir_util_vers') %}
{% set dir_rapi_vers = salt['pillar.get']('dir_rapi_vers') %}

{#----------------------------------------------------------------------------#}
{# get manifest_id #}
{#----------------------------------------------------------------------------#}
{% if manifest_id is not defined or manifest_id == '' %}
{% set manifest_id = salt['grains.get']('manifest_id') %}
{% endif %}
{% if manifest_id is not defined or manifest_id == '' %}
{% set manifest_id = salt['pillar.get'](pod_config + ':manifest_id') %}
{% endif %}
{% if manifest_id is not defined or manifest_id == '' %}
{% set manifest_id = salt['pillar.get'](pod_defaults + ':manifest_id') %}
{% endif %}

{#----------------------------------------------------------------------------#}
{# next precedence: get symphony versions from grains #}
{#----------------------------------------------------------------------------#}
{% if sbe_install_latest is not defined or sbe_install_latest == '' %}
{% set sbe_install_latest = salt['grains.get']('sbe_install_latest') %}
{% endif %}
{% if sfe_install_latest is not defined or sfe_install_latest == '' %}
{% set sfe_install_latest = salt['grains.get']('sfe_install_latest') %}
{% endif %}
{% if sbe_vers is not defined or sbe_vers == '' %}
{% set sbe_vers = salt['grains.get']('sbe_vers') %}
{% endif %}
{% if sfe_admin_vers is not defined or sfe_admin_vers == '' %}
{% set sfe_admin_vers = salt['grains.get']('sfe_admin_vers') %}
{% endif %}
{% if sfe_login_vers is not defined or sfe_login_vers == '' %}
{% set sfe_login_vers = salt['grains.get']('sfe_login_vers') %}
{% endif %}
{% if sfe_client_vers is not defined or sfe_client_vers == '' %}
{% set sfe_client_vers = salt['grains.get']('sfe_client_vers') %}
{% endif %}
{% if sfe_embedded_vers is not defined or sfe_embedded_vers == '' %}
{% set sfe_embedded_vers = salt['grains.get']('sfe_embedded_vers') %}
{% endif %}
{% if sfe_popout_vers is not defined or sfe_popout_vers == '' %}
{% set sfe_popout_vers = salt['grains.get']('sfe_popout_vers') %}
{% endif %}

{% if hz_vers is not defined or hz_vers == '' %}
{% set hz_vers = salt['grains.get']('hz_vers') %}
{% endif %}

{% if dir_util_vers is not defined or dir_util_vers == '' %}
{% set dir_util_vers = salt['grains.get']('dir_util_vers') %}
{% endif %}
{% if dir_rapi_vers is not defined or dir_rapi_vers == '' %}
{% set dir_rapi_vers = salt['grains.get']('dir_rapi_vers') %}
{% endif %}

{#----------------------------------------------------------------------------#}
{# next precedence: get symphony versions from manifest #}
{#----------------------------------------------------------------------------#}

{% if manifest_id != '' %}
{% if sbe_vers is not defined or sbe_vers == '' %}
{% set sbe_vers = salt['pillar.get']( manifest + ':' + manifest_id + ':sbe_vers') %}
{% endif %}
{% if sfe_admin_vers is not defined or sfe_admin_vers == '' %}
{% set sfe_admin_vers = salt['pillar.get']( manifest + ':' + manifest_id + ':sfe_admin_vers') %}
{% endif %}
{% if sfe_login_vers is not defined or sfe_login_vers == '' %}
{% set sfe_login_vers = salt['pillar.get']( manifest + ':' + manifest_id + ':sfe_login_vers') %}
{% endif %}
{% if sfe_client_vers is not defined or sfe_client_vers == '' %}
{% set sfe_client_vers = salt['pillar.get']( manifest + ':' + manifest_id + ':sfe_client_vers') %}
{% endif %}
{% if sfe_embedded_vers is not defined or sfe_embedded_vers == '' %}
{% set sfe_embedded_vers = salt['pillar.get']( manifest + ':' + manifest_id + ':sfe_embedded_vers') %}
{% endif %}
{% if sfe_popout_vers is not defined or sfe_popout_vers == '' %}
{% set sfe_popout_vers = salt['pillar.get']( manifest + ':' + manifest_id + ':sfe_popout_vers') %}
{% endif %}
{% endif %}

{#----------------------------------------------------------------------------#}
{# next precedence: get symphony versions from pillar pod_config #}
{#----------------------------------------------------------------------------#}
{% if sbe_install_latest is not defined or sbe_install_latest == '' %}
{% set sbe_install_latest = salt['pillar.get'](pod_config + ':sbe_install_latest') %}
{% endif %}
{% if sfe_install_latest is not defined or sfe_install_latest == '' %}
{% set sfe_install_latest = salt['pillar.get'](pod_config + ':sfe_install_latest') %}
{% endif %}
{% if sbe_vers is not defined or sbe_vers == '' %}
{% set sbe_vers = salt['pillar.get'](pod_config + ':sbe_vers') %}
{% endif %}
{% if sfe_admin_vers is not defined or sfe_admin_vers == '' %}
{% set sfe_admin_vers = salt['pillar.get'](pod_config + ':sfe_admin_vers') %}
{% endif %}
{% if sfe_login_vers is not defined or sfe_login_vers == '' %}
{% set sfe_login_vers = salt['pillar.get'](pod_config + ':sfe_login_vers') %}
{% endif %}
{% if sfe_client_vers is not defined or sfe_client_vers == '' %}
{% set sfe_client_vers = salt['pillar.get'](pod_config + ':sfe_client_vers') %}
{% endif %}
{% if sfe_embedded_vers is not defined or sfe_embedded_vers == '' %}
{% set sfe_embedded_vers = salt['pillar.get'](pod_config + ':sfe_embedded_vers') %}
{% endif %}
{% if sfe_popout_vers is not defined or sfe_popout_vers == '' %}
{% set sfe_popout_vers = salt['pillar.get'](pod_config + ':sfe_popout_vers') %}
{% endif %}

{% if hz_vers is not defined or hz_vers == '' %}
{% set hz_vers = salt['pillar.get'](pod_config + ':hz_vers') %}
{% endif %}

{% if dir_util_vers is not defined or dir_util_vers == '' %}
{% set dir_util_vers = salt['pillar.get'](pod_config + ':dir_util_vers') %}
{% endif %}
{% if dir_rapi_vers is not defined or dir_rapi_vers == '' %}
{% set dir_rapi_vers = salt['pillar.get'](pod_config + ':dir_rapi_vers') %}
{% endif %}

{#----------------------------------------------------------------------------#}
{# next precedence: get symphony versions from pillar default for this env #}
{#----------------------------------------------------------------------------#}
{% if sbe_install_latest is not defined or sbe_install_latest == '' %}
{% set sbe_install_latest = salt['pillar.get'](pod_defaults + ':sbe_install_latest') %}
{% endif %}
{% if sfe_install_latest is not defined or sfe_install_latest == '' %}
{% set sfe_install_latest = salt['pillar.get'](pod_defaults + ':sfe_install_latest') %}
{% endif %}
{% if sbe_vers is not defined or sbe_vers == '' %}
{% set sbe_vers = salt['pillar.get'](pod_defaults + ':sbe_vers') %}
{% endif %}
{% if sfe_admin_vers is not defined or sfe_admin_vers == '' %}
{% set sfe_admin_vers = salt['pillar.get'](pod_defaults + ':sfe_admin_vers') %}
{% endif %}
{% if sfe_login_vers is not defined or sfe_login_vers == '' %}
{% set sfe_login_vers = salt['pillar.get'](pod_defaults + ':sfe_login_vers') %}
{% endif %}
{% if sfe_client_vers is not defined or sfe_client_vers == '' %}
{% set sfe_client_vers = salt['pillar.get'](pod_defaults + ':sfe_client_vers') %}
{% endif %}
{% if sfe_embedded_vers is not defined or sfe_embedded_vers == '' %}
{% set sfe_embedded_vers = salt['pillar.get'](pod_defaults + ':sfe_embedded_vers') %}
{% endif %}
{% if sfe_popout_vers is not defined or sfe_popout_vers == '' %}
{% set sfe_popout_vers = salt['pillar.get'](pod_defaults + ':sfe_popout_vers') %}
{% endif %}

{% if hz_vers is not defined or hz_vers == '' %}
{% set hz_vers = salt['pillar.get'](pod_defaults + ':hz_vers') %}
{% endif %}

{% if dir_util_vers is not defined or dir_util_vers == '' %}
{% set dir_util_vers = salt['pillar.get'](pod_defaults + ':dir_util_vers') %}
{% endif %}
{% if dir_rapi_vers is not defined or dir_rapi_vers == '' %}
{% set dir_rapi_vers = salt['pillar.get'](pod_defaults + ':dir_rapi_vers') %}
{% endif %}

{#----------------------------------------------------------------------------#}
{# if nothing specified anywhere - set to install latest #}
{#----------------------------------------------------------------------------#}
{% if sbe_vers is not defined or sbe_vers == '' %}
{% set sbe_install_latest = True %}
{% endif %}

{% if (sfe_admin_vers is not defined or sfe_admin_vers == '') and
      (sfe_login_vers is not defined or sfe_login_vers == '') and
      (sfe_client_vers is not defined or sfe_client_vers == '') and
      (sfe_embedded_vers is not defined or sfe_embedded_vers == '') and
      (sfe_popout_vers is not defined or sfe_popout_vers == '') %}

{% set sfe_install_latest = True %}
{% endif %}

{#----------------------------------------------------------------------------#}
{# output vers #}
{#----------------------------------------------------------------------------#}

vers_sbe_test1:
  cmd.run:
    - name: echo pod_defaults {{ pod_defaults }}

vers_sbe_test2:
  cmd.run:
    - name: echo pod_config {{ pod_config }}

vers_sbe_install_latest:
  cmd.run:
    - name: echo "sbe_install_latest set to {{ sbe_install_latest }}"

vers_sfe_install_latest:
  cmd.run:
    - name: echo "sfe_install_latest set to {{ sfe_install_latest }}"

vers_sbe_vers:
  cmd.run:
    - name: echo "sbe_vers set to {{ sbe_vers }}"

vers_sfe_admin_vers:
  cmd.run:
    - name: echo "sfe_admin_vers set to {{ sfe_admin_vers }}"

vers_sfe_login_vers:
  cmd.run:
    - name: echo "sfe_login_vers set to {{ sfe_login_vers }}"

vers_sfe_client_vers:
  cmd.run:
    - name: echo "sfe_client_vers set to {{ sfe_client_vers }}"

vers_sfe_embedded_vers:
  cmd.run:
    - name: echo "sfe_embedded_vers set to {{ sfe_embedded_vers }}"

vers_sfe_popout_vers:
  cmd.run:
    - name: echo "sfe_popout_vers set to {{ sfe_popout_vers }}"

vers_dir_util_vers:
  cmd.run:
    - name: echo "dir_util_vers set to {{ dir_util_vers }}"

vers_dir_rapi_vers:
  cmd.run:
    - name: echo "dir_rapi_vers set to {{ dir_rapi_vers }}"

vers_hz_vvers:
  cmd.run:
    - name: echo "hz_vers set to {{ hz_vers }}"
