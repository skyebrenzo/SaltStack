{% from 'common/env_vars.sls' import env,stype,os,hostname,domain %}
{% from 'cloud/inc.sls' import client_short,client_group,
                               pod_env,pod_type,pod_name,pod_config,
                               pod_id,pod_eid,
                               pod_region,pod_logical_region,pod_instance,
                               pod_name_underscores,
                               profiles_servers_list,
                               hostname_prefix,
                               repo_user,repo_group %}

{% set profiles_dir = '/etc/salt/cloud.profiles.d' %}

{% if pod_id is not defined or pod_id == '' %} #{

cloud_profile_check_pillar:
  cmd.run:
    - name: echo "unable to get pod_id from pillars"

#}
{% else %} #{

cloud_profile_start:
  cmd.run:
    - name: echo "generating profiles for {{ client_short }} / {{ client_group }}"

cloud_profile_pod_name:
  cmd.run:
    - name: echo "pod_name:"" {{ pod_name }}"

cloud_profile_pod_region:
  cmd.run:
    - name: echo "pod_region:"" {{ pod_region }}"

cloud_profile_file:
  file.managed:
    - name: {{ profiles_dir }}/{{ pod_name }}-{{ pod_region }}.conf
    - source: salt://cloud/aws/profiles/prof.jinja
    - user: {{ repo_user }}
    - group: {{ repo_group }}
    - mode: 644
    - makedirs: True
    - template: jinja
    - defaults:
        client_short: {{ client_short }}
        client_group: {{ client_group }}
        pod_env: {{ pod_env }}
        pod_type: {{ pod_type }}
        pod_region: {{ pod_region }}
        pod_logical_region: {{ pod_logical_region }}
        pod_instance: {{ pod_instance }}
        pod_name: {{ pod_name }}
        pod_name_underscores: {{ pod_name_underscores }}
        pod_id: {{ pod_id }}
        pod_eid: {{ pod_eid }}
        hostname_prefix: {{ hostname_prefix }}

{% for server in profiles_servers_list %}
cloud_profile_{{ server }}:
  file.managed:
    - name: {{ profiles_dir }}/{{ pod_name }}-{{ pod_region }}-{{ server }}.conf
    - source: salt://cloud/aws/profiles/prof_{{ server }}.jinja
    - user: {{ repo_user }}
    - group: {{ repo_group }}
    - mode: 644
    - makedirs: True
    - template: jinja
    - defaults:
        client_short: {{ client_short }}
        client_group: {{ client_group }}
        pod_env: {{ pod_env }}
        pod_type: {{ pod_type }}
        pod_region: {{ pod_region }}
        pod_logical_region: {{ pod_logical_region }}
        pod_instance: {{ pod_instance }}
        pod_name: {{ pod_name }}
        pod_name_underscores: {{ pod_name_underscores }}
        pod_id: {{ pod_id }}
        pod_eid: {{ pod_eid }}
        hostname_prefix: {{ hostname_prefix }}
{% endfor %}

{% endif %} #}
