{% from 'common/env_vars.sls' import pod_region,env,stype,os,hostname,domain with context %}

{% set pod = pillar['pod'] %}
{% set profiles_dir = '/etc/salt/cloud.profiles.d' %}
{% set key_key = 'salt-aws-' + env + '-' + pod_region + '-' + pod %}

{% set aws_key_id = pillar[key_key]['keyid'] %}
{% set aws_key_key = pillar[key_key]['key'] %}

{% set salt_master = salt['grains.get']('master', '') + '.' + domain %}
{% set salt_master_ip = salt['grains.get']('ec2:public_ipv4', '') %}

cloud_profile_start:
  cmd.run:
    - name: echo "generating profiles for {{ pillar['pod'] }}"

cloud_profile_key_key:
  cmd.run:
    - name: echo "aws key key is - {{ key_key }}"

cloud_profile_get_aws_key:
  cmd.run:
    - name: echo "{{ aws_key_id }} - {{ aws_key_key }}"

cloud_profile_pod_region:
  cmd.run:
    - name: echo "pod_region - {{ pod_region }}"

cloud_profile_file:
  file.managed:
    - name: {{ profiles_dir }}/{{ pod }}.conf
    - source: salt://cloud/aws/profiles/prof.jinja
    - user: centos
    - group: centos
    - mode: 644
    - makedirs: True
    - template: jinja
    - defaults:
        env: {{ env }}
        salt_master: {{ salt_master }}
        salt_master_ip: {{ salt_master_ip }}
        key_id: {{ aws_key_id }}
        key: {{ aws_key_key }}

