{% from 'common/env_vars.sls' import env,stype,os,hostname,domain with context %}
{% from 'cloud/inc.sls' import client_short,client_group,
                               pod_name,pod_name_underscores,
                               pod_env,pod_type,
                               pod_id,pod_eid,
                               pod_region,pod_region_underscores,
                               pod_config,
                               av1_profile_prefix,
                               av2_profile_prefix,
                               av3_profile_prefix,
                               hostname_prefix,vanity_name,
                               repo_user,repo_group %}

{% set maps_dir = '/etc/salt/cloud.maps.d' %}

{% set pod_id = salt['pillar.get'](pod_config + ':pod_id') %}

{% if pod_id is not defined or pod_id == '' %} #{

cloud_maps_check_pillar:
  cmd.run:
    - name: echo "unable to get pod_id from pillars"

#}
{% else %} #{

cloud_maps_allinone_start:
  cmd.run:
    - name: echo "generating allinone / aha maps for:"" {{ pod_name }}"

cloud_maps_allinone:
  file.managed:
    - name: {{ maps_dir }}/{{ pod_name }}-{{ pod_region }}-allinone.map
    - source: salt://cloud/aws/maps/map_allinone.jinja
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
        pod_config: {{ pod_config}}
        av1_profile_prefix: {{ av1_profile_prefix }}
        av2_profile_prefix: {{ av2_profile_prefix }}
        av3_profile_prefix: {{ av3_profile_prefix }}
        hostname_prefix: {{ hostname_prefix }}
        vanity_name: {{ vanity_name }}

cloud_maps_aha_global:
  file.managed:
    - name: {{ maps_dir }}/{{ pod_name }}-{{ pod_region }}-aha-global.map
    - source: salt://cloud/aws/maps/map_aha_global.jinja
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
        pod_config: {{ pod_config}}
        av1_profile_prefix: {{ av1_profile_prefix }}
        av2_profile_prefix: {{ av2_profile_prefix }}
        av3_profile_prefix: {{ av3_profile_prefix }}
        hostname_prefix: {{ hostname_prefix }}
        vanity_name: {{ vanity_name }}

cloud_maps_aha_large:
  file.managed:
    - name: {{ maps_dir }}/{{ pod_name }}-{{ pod_region }}-aha-large.map
    - source: salt://cloud/aws/maps/map_aha_large.jinja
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
        pod_config: {{ pod_config}}
        av1_profile_prefix: {{ av1_profile_prefix }}
        av2_profile_prefix: {{ av2_profile_prefix }}
        av3_profile_prefix: {{ av3_profile_prefix }}
        hostname_prefix: {{ hostname_prefix }}
        vanity_name: {{ vanity_name }}

cloud_maps_aha_med:
  file.managed:
    - name: {{ maps_dir }}/{{ pod_name }}-{{ pod_region }}-aha-med.map
    - source: salt://cloud/aws/maps/map_aha_med.jinja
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
        pod_config: {{ pod_config}}
        av1_profile_prefix: {{ av1_profile_prefix }}
        av2_profile_prefix: {{ av2_profile_prefix }}
        av3_profile_prefix: {{ av3_profile_prefix }}
        hostname_prefix: {{ hostname_prefix }}
        vanity_name: {{ vanity_name }}

cloud_maps_aha_med_2az:
  file.managed:
    - name: {{ maps_dir }}/{{ pod_name }}-{{ pod_region }}-aha-med-2az.map
    - source: salt://cloud/aws/maps/map_aha_med_2az.jinja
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
        pod_config: {{ pod_config}}
        av1_profile_prefix: {{ av1_profile_prefix }}
        av2_profile_prefix: {{ av2_profile_prefix }}
        av3_profile_prefix: {{ av3_profile_prefix }}
        hostname_prefix: {{ hostname_prefix }}
        vanity_name: {{ vanity_name }}


cloud_maps_aha_sm:
  file.managed:
    - name: {{ maps_dir }}/{{ pod_name }}-{{ pod_region }}-aha-sm.map
    - source: salt://cloud/aws/maps/map_aha_sm.jinja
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
        pod_config: {{ pod_config}}
        av1_profile_prefix: {{ av1_profile_prefix }}
        av2_profile_prefix: {{ av2_profile_prefix }}
        av3_profile_prefix: {{ av3_profile_prefix }}
        hostname_prefix: {{ hostname_prefix }}
        vanity_name: {{ vanity_name }}

cloud_maps_aha_sm_2az:
  file.managed:
    - name: {{ maps_dir }}/{{ pod_name }}-{{ pod_region }}-aha-sm-2az.map
    - source: salt://cloud/aws/maps/map_aha_sm_2az.jinja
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
        pod_config: {{ pod_config}}
        av1_profile_prefix: {{ av1_profile_prefix }}
        av2_profile_prefix: {{ av2_profile_prefix }}
        av3_profile_prefix: {{ av3_profile_prefix }}
        hostname_prefix: {{ hostname_prefix }}
        vanity_name: {{ vanity_name }}

{% endif %} #}

