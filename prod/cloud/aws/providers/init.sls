{% from 'common/env_vars.sls' import env,stype,os,hostname,domain,salt_data_dir %}
{% from 'cloud/inc.sls' import client_short,client_group,
                               pod_env,pod_type,pod_config,
                               pod_region,pod_logical_region,pod_instance,
                               pod_name,pod_name_underscores,
                               repo_user,repo_group %}

{% set salt_iam_user = 'access_keys:' + pod_name + '-salt' %}
{% set salt_access_key = salt['pillar.get'](pod_config + ':' + salt_iam_user + ':access_key') %}
{% set salt_secret_key = salt['pillar.get'](pod_config + ':' + salt_iam_user + ':secret_access_key') %}

{% if not salt_access_key %}
{% set salt_iam_user = 'access_keys:' + client_short + '-salt' %}
{% set salt_access_key = salt['pillar.get'](pod_config + ':' + salt_iam_user + ':access_key') %}
{% set salt_secret_key = salt['pillar.get'](pod_config + ':' + salt_iam_user + ':secret_access_key') %}
{% endif %}

{% set providers_dir = '/etc/salt/cloud.providers.d' %}

{% set salt_master = salt['grains.get']('master', '') + '.' + domain %}
{% set salt_master_public_ip = salt['grains.get']('ec2:public_ipv4', '') %}
{% set salt_master_private_ip = salt['grains.get']('ec2:local_ipv4', '') %}
{% set prod_salt_public_ip = '52.1.224.221' %}
{% set prod_salt1_public_ip = '52.6.124.54' %}
{% set prod_salt2_public_ip = '52.5.205.91' %}
{% set prod_salt1_private_ip = '10.10.3.250' %}
{% set prod_salt2_private_ip = '10.10.4.77' %}

{% set salt_masters = salt['pillar.get'](pod_config + ':salt_masters') %}
{% if salt_masters is not defined or salt_masters == '' %}
{% set salt_masters = salt['pillar.get']('pod_defaults' + ':salt_masters') %}
{% endif %}

# use when private IPs and cross-pod communications are turned on
{# set salt_master_ip = salt['grains.get']('ec2:private_ip', '') #}
{% set hadoop_ssh_keys_dir = salt_data_dir + '/_a_binaries/keys' %}

{% if salt_access_key is not defined or salt_access_key == '' %} #{

cloud_providers_no_access_key:
  cmd.run:
    - name: echo "salt_access_key not found in pillars"

#}
{% else %} #{

cloud_providers_start:
  cmd.run:
    - name: echo "generating providers for {{ client_short }} / {{ client_group }}"

cloud_providers_client_short:
  cmd.run:
    - name: echo "client_short:"" {{ client_short }}"

cloud_providers_client_group:
  cmd.run:
    - name: echo "client_group:"" {{ client_group }}"

cloud_providers_pod_name:
  cmd.run:
    - name: echo "pod_name:"" {{ pod_name }}"

cloud_providers_pod_env:
  cmd.run:
    - name: echo "pod_env:"" {{ pod_env }}"

cloud_providers_pod_region:
  cmd.run:
    - name: echo "pod_region:"" {{ pod_region }}"

cloud_providers_salt_iam_user:
  cmd.run:
    - name: echo "salt_iam_user:"" {{ salt_iam_user }}"

cloud_providers_file:
  file.managed:
    - name: {{ providers_dir }}/{{ pod_name }}-{{ pod_region }}.conf
    - source: salt://cloud/aws/providers/providers.jinja
    - user: {{ repo_user }}
    - group: {{ repo_group }}
    - mode: 644
    - makedirs: True
    - template: jinja
    - defaults:
        pod_name: {{ pod_name }}
        pod_name_underscores: {{ pod_name_underscores }}
        client_short: {{ client_short }}
        client_group: {{ client_group }}
        pod_env: {{ pod_env }}
        pod_type: {{ pod_type }}
        pod_logical_region: {{ pod_logical_region }}
        pod_instance: {{ pod_instance }}
        salt_masters: {{ salt_masters }}
        salt_master: {{ salt_master }}
        salt_master_public_ip: {{ salt_master_public_ip }}
        salt_master_private_ip: {{ salt_master_private_ip }}
        key_id: {{ salt_access_key }}
        key: {{ salt_secret_key }}

cloud_providers_keygen:
  cmd.run:
    - name: ssh-keygen -f {{ hadoop_ssh_keys_dir }}/{{ client_short }}-{{ client_group }}-rsa
    - unless: test -e {{ hadoop_ssh_keys_dir }}/{{ client_short }}-{{ client_group }}-rsa

cloud_providers_key_perms:
  cmd.run:
    - name: chown -R {{ repo_user }}.{{ repo_group }} {{ hadoop_ssh_keys_dir }}

{% endif %} #}
