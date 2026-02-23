{% from 'common/env_vars.sls' import env,stype,os,hostname,domain,
                                     pod_region,pod_name,repo_base_url,
                                     allinone,allinone_ha,
                                     pod_defaults,pod_config,client_short,
                                     cloud_provider  %}
{% from 'elk/env_vars.sls' import elastics %}

{% set install_dir = pillar['elk']['master']['elasticsearch']['install_dir'] %}
{% set kopf_plugin_tgz = 'kopf-1.6.1.tgz' %}

{% set user = pillar['elk']['master']['elasticsearch']['user'] %}
{% set group = pillar['elk']['master']['elasticsearch']['group'] %}

elk_plugin_elasticsearch_kopf_uninstall_old_version:
    cmd.run:
      - name: {{ install_dir }}/bin/plugin --remove kopf
      - runas: {{ user }}

# as of 2018, elasticsearch-kopf v1.6.1 is no longer downloadable
# so, we must install via tarball from repo.symphony.com (see below)
#elk_plugin_elasticsearch_kopf:
#    cmd.run:
#      - name: {{ install_dir }}/bin/plugin -install lmenezes/elasticsearch-kopf/v1.6.1
#      - runas: {{ user }}
#      - unless:  test -d {{ install_dir }}/plugins/kopf
#

elk_plugin_elasticsearch_kopf_tgz:
  cmd.run:
    - name: wget --no-check-certificate -O {{ kopf_plugin_tgz }} '{{ repo_base_url }}/artifactory/services/elasticsearch/elasticsearch/plugins/{{ kopf_plugin_tgz }}'
    - cwd: {{ install_dir }}/plugins
    - runas: {{ user }}
    - unless: test -f {{ install_dir }}/plugins/{{ kopf_plugin_tgz }}

elk_plugin_elasticsearch_kopf_untar:
  cmd.run:
    - name: tar -xvzf {{ kopf_plugin_tgz }}
    - cwd: {{ install_dir }}/plugins
    - runas: {{ user }}

