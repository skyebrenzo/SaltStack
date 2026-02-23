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
                               maps_servers_list,
                               repo_user,repo_group %}

{% set maps_dir = '/etc/salt/cloud.maps.d' %}

cloud_maps_full_pod_concat_start:
  cmd.run:
    - name: echo "concatenating maps for FULL POD:"" {{ pod_name }}"

{# FULL POD #}
cloud_maps_full_pod_perms:
  file.managed:
    - name: {{ maps_dir }}/{{ pod_name }}-{{ pod_region }}-pod.map
    - source:
    - user: {{ repo_user }}
    - group: {{ repo_group }}
    - mode: 644

cloud_maps_full_pod_create:
  cmd.run:
    - name:  echo "# Map for POD {{ pod_name }}" > {{ pod_name }}-{{ pod_region }}-pod.map
    - cwd: {{ maps_dir }}
    - runas: {{ repo_user }}

{% for server in maps_servers_list %}
cloud_maps_full_pod_concat_{{ server }}:
  cmd.run:
    - name: |
        cat {{ pod_name }}-{{ pod_region }}-{{ server }}.map >> {{ pod_name }}-{{ pod_region }}-pod.map
    - cwd: {{ maps_dir }}
    - runas: {{ repo_user }}
{% endfor %}
