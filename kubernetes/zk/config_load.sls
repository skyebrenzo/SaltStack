{#
 # Description
 #  - this state uses wenger to load zookeeper configs
 #  - this state is critical and we "failhard" if there is any error
 #  - this is because any related states would likely not work without correct zookeeper configs
-#}

{% from 'common/env_vars.sls' import pod_region,env,pod_name,short_region,hostname,domain,user,group,zk_quorum %}
{% from 'zk/vers.sls' import vers_major, vers_minor, vers_patch %}

{% set dcm_dir = '/data/dcm' %}
{% set zk_config_file = pod_name + '.json' %}

{% set version = vers_major|string + '.' + vers_minor|string + '.' + vers_patch|string %}

{% if env == 'deathstar' or env == 'hyperdrive' or env == 'kubernetes' %}
{% set env = 'DEV' %}
{% endif %}

{% if env == 'uat' or env == 'stage' %}
{% set dcm_env = 'PROD' %}
{% else %}
{% set dcm_env = env.upper() %}
{% endif %}


config_load_dcm_dir:
  file.directory:
    - name: /data/dcm
    - user: {{ user }}
    - group: {{ group }}
    - mode: 755

{% set zk_boot = salt['grains.get']('zk_boot', False) %}

{% if zk_boot == True %} #{

config_load_dcm:
  cmd.run:
    - failhard: True
    - name: cd /data/utils/sbin/; ./wenger.sh conf-deployer -fromSymphonyFile {{ dcm_dir }}/{{ zk_config_file }} -toServer {{ zk_quorum }} -overwriteExisting

config_load_dcm_activate:
  cmd.run:
    - failhard: True
    - name: cd /data/utils/sbin/; ./wenger.sh conf-deployer -setActiveVersion {{ version }} {{ dcm_env }} {{ zk_quorum }} -overwriteExisting

{% endif %}
