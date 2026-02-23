{% from 'common/env_vars.sls' import env,stype,os,hostname,domain with context %}
{% from 'cloud/inc.sls' import client_short,client_group,
                               pod_name,pod_name_underscores,
                               pod_env,pod_type,
                               pod_id,pod_eid,
                               pod_region,pod_region_underscores,
                               av1_profile_prefix,
                               av2_profile_prefix,
                               av3_profile_prefix,
                               hostname_prefix,vanity_name,
                               repo_user,repo_group %}

{% set maps_dir = '/etc/salt/cloud.maps.d' %}

cloud_maps_uat_concat_start:
  cmd.run:
    - name: echo "concatenating maps for UAT POD:"" {{ pod_name }}"

cloud_maps_uat_create:
  cmd.run:
    - name: echo "# Map for UAT POD {{ pod_name }}" > {{ maps_dir }}/{{ pod_name }}-{{ pod_region }}-uat.map.step1

cloud_maps_uat_concat_allinone:
  cmd.run:
    - name: cat {{ maps_dir }}/{{ pod_name }}-{{ pod_region }}-uat.map.step1 {{ maps_dir }}/{{ pod_name }}-{{ pod_region }}-allinone.map  > {{ maps_dir }}/{{ pod_name }}-{{ pod_region }}-uat.map.step2

cloud_maps_uat_concat_monitor:
  cmd.run:
    - name: cat {{ maps_dir }}/{{ pod_name }}-{{ pod_region }}-uat.map.step2 {{ maps_dir }}/{{ pod_name }}-{{ pod_region }}-monitor.map  > {{ maps_dir }}/{{ pod_name }}-{{ pod_region }}-uat.map.step3

cloud_maps_uat_fix_env:
  cmd.run:
    - name: sed 's/env':'.*$/env':' uat/' {{ maps_dir }}/{{ pod_name }}-{{ pod_region }}-uat.map.step3 > {{ maps_dir }}/{{ pod_name }}-{{ pod_region }}-uat.map

cloud_maps_uat_perms:
  file.managed:
    - name: {{ maps_dir }}/{{ pod_name }}-{{ pod_region }}-uat.map
    - source:
    - user: {{ repo_user }}
    - group: {{ repo_group }}
    - mode: 644
