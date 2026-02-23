{% from 'common/env_vars.sls' import env,stype,os,hostname,domain,
                                     pod_region,pod_name,repo_base_url,
                                     allinone,allinone_ha,
                                     pod_defaults,pod_config,client_short,
                                     cloud_provider  %}
{% from 'elk/env_vars.sls' import elastics %}
{% set user = pillar['elk']['master']['elasticsearch']['user'] %}
{% set group = pillar['elk']['master']['elasticsearch']['group'] %}

{% set install_dir = pillar['elk']['master']['elasticsearch']['install_dir'] %}
{% set conf_dir = pillar['elk']['master']['elasticsearch']['conf_dir'] %}
{% set data_dir = pillar['elk']['master']['elasticsearch']['data_dir'] %}
{% set log_dir = pillar['elk']['master']['elasticsearch']['log_dir'] %}
{% set template_dir = pillar['elk']['master']['elasticsearch']['template_dir'] %}
{% set backup_dir = pillar['elk']['master']['elasticsearch']['backup_dir'] %}


{% set aws_access_key =
          salt['pillar.get'](pod_config + ':access_keys:' + pod_name + '-elk' + ':access_key') %}
{% if not aws_access_key %}
{% set aws_access_key =
          salt['pillar.get'](pod_config + ':access_keys:' + client_short + '-elk' + ':access_key') %}
{% endif %}

{% set aws_secret_key =
          salt['pillar.get'](pod_config + ':access_keys:' + pod_name + '-elk' + ':secret_access_key') %}
{% if not aws_secret_key %}
{% set aws_secret_key =
          salt['pillar.get'](pod_config + ':access_keys:' + client_short + '-elk' + ':secret_access_key') %}
{% endif %}

elk_elasticsearch_log_dir:
  file.directory:
    - name: {{ conf_dir }}/curator
    - user: {{ user }}
    - group: {{ group }}
    - dir_mode: 0750
    - recurse:
      - user
      - group

elk_elasticsearch_curator_config:
  file.managed:
  - name: {{ conf_dir }}/curator/curator.yml
  - source: salt://elk/elaticsearchv2/files/curator.yml
  - group: elasticsearch
  - mode: 640
  - template: jinja
  - defaults:
      log_dir: {{ log_dir }}
      hostname: {{ grains['host'] }}
      region: {{ grains['ec2']['region'] }}
      aws_access_key: {{ aws_access_key }}
      aws_secret_key: {{ aws_secret_key }}

elk_elasticsearch_curator_action_config:
  file.managed:
  - name: /{{ conf_dir}}/curator/curator_actions.yml
  - source: salt://elk/elasticsearchv2/files/curator_actions.yml
  - group: elasticsearch
  - mode: 640
  - template: jinja

elk_elasticsearch_curator_cron:
  cron.present:
    - name: "curator --config /{{conf_dir}}/curator/curator.yml /{{conf_dir}}/curator/curator_actions.yml >/dev/null"
    - user: elasticsearch
    - minute: random
    - hour: 1

elasticsearch_curator_cron_path:
  cron.env_present:
    - name: PATH
    - user: elasticsearch
    - value: /usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin
    - require_in:
      - cron: elk_elasticsearch_curator_cron

elasticsearch_curator_log:
  file.managed:
  - name: {{ log_dir }}/curator.log
  - user: elasticsearch
  - group: elasticsearch
