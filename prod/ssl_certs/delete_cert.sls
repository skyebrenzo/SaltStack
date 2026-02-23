{% set pod_config = salt['pillar.get']('pod_config') %}
{% set action = 'delete_cert' %}
{% set aws_profile = salt['pillar.get'](pod_config + ':AWS_PROFILE','')  %}
{% set region = salt['pillar.get'](pod_config + ':REGION', '') %}
{% set cert_count = salt['pillar.get'](pod_config + ':cert_count', '') %}
{% set python_dir = '/srv/salt/prod/ssl_certs/files/' %}
{% set filename_root = pod_config + '-' ~ cert_count %}
{% set cert_name = salt['pillar.get']('cert_name', '') %}
{% if cert_name != '' %}
{% set filename_root = cert_name %}
{% endif %}

{# To run: #}
{# sudo salt 'dev-salt1' state.sls ssl_certs.delete_cert pillar="{'pod_config':'sym-dev14-dev-chat-glb-1'}" saltenv=dev #}
{# sudo salt 'dev-salt1' state.sls ssl_certs.delete_cert pillar="{'pod_config':'sym-dev14-dev-chat-glb-1', 'cert_name':'2015-09-24-symphony-ssl'}" saltenv=dev #}

delete_cert_step1:
  cmd.run:
    - name: |
            echo "action:             {{ action }}"
            echo "pod_config:         {{ pod_config }}"
            echo "filename_root:      {{ filename_root }}"
            echo "cert_name:          {{ cert_name }}"
            echo "AWS PROFILE:        {{ aws_profile }}"
            echo "AWS REGION:         {{ region }}"

delete_cert_step2:
  cmd.run:
    - name: python certs.py --action {{ action }} --profile_name {{ aws_profile }} --region_name {{ region }} --filename_root {{ filename_root }}
    - cwd: {{ python_dir }}
