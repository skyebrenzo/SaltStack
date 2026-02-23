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

cloud_maps_monitor_start:
  cmd.run:
    - name: echo "generating monitor map for:"" {{ pod_name }}"

cloud_maps_monitor:
  file.managed:
    - name: {{ maps_dir }}/{{ pod_name }}-{{ pod_region }}-monitor.map
    - source: salt://cloud/aws/maps/map_monitor.jinja
    - user: {{ repo_user }}
    - group: {{ repo_group }}
    - mode: 644
    - makedirs: True
    - template: jinja
    - defaults:
        pod_name: {{ pod_name }}
        pod_env: {{ pod_env }}
        pod_id: {{ pod_id }}
        pod_eid: {{ pod_eid }}
        pod_region: {{ pod_region}}
        av1_profile_prefix: {{ av1_profile_prefix }}
        av2_profile_prefix: {{ av2_profile_prefix }}
        av3_profile_prefix: {{ av3_profile_prefix }}
        hostname_prefix: {{ hostname_prefix }}
        vanity_name: {{ vanity_name }}

