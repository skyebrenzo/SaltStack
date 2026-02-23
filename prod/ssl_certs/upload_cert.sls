{% set pod_config = salt['pillar.get']('pod_config') %}
{% set action = 'upload_cert' %}
{% set aws_profile = salt['pillar.get'](pod_config + ':AWS_PROFILE','')  %}
{% set region = salt['pillar.get'](pod_config + ':REGION', '') %}
{% set cert_count = salt['pillar.get'](pod_config + ':cert_count', '') %}
{% set python_dir = '/srv/salt/prod/ssl_certs/files/' %}
{% set certs_base_dir = '/data/salt/_a_binaries/certs/' %}
{% set out_dir = certs_base_dir + pod_config + '/' ~ cert_count + '/' %}
{% set filename_root = pod_config + '-' ~ cert_count %}

{# To run: #}
{# sudo salt 'dev-salt1' state.sls ssl_certs.upload_cert pillar="{'pod_config':'sym-dev14-dev-chat-glb-1'}" saltenv=dev #}

delete_cert_step1:
  cmd.run:
    - name: |
            echo "action:          {{ action }}"
            echo "pod_config:      {{ pod_config }}"
            echo "out_dir:         {{ out_dir }}"
            echo "filename_root:   {{ filename_root }}"
            echo "AWS PROFILE:     {{ aws_profile }}"
            echo "AWS REGION:      {{ region }}"

delete_cert_step2:
  cmd.run:
    - name: python certs.py --action {{ action }} --profile_name {{ aws_profile }} --region_name {{ region }} --out_dir {{ out_dir }} --filename_root {{ filename_root }}
    - cwd: {{ python_dir }}
