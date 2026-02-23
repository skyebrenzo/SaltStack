{% set pod_config = salt['pillar.get']('pod_config') %}
{% set action = 'list_certs' %}
{% set aws_profile = salt['pillar.get'](pod_config + ':AWS_PROFILE','')  %}
{% set region = salt['pillar.get'](pod_config + ':REGION', '') %}
{% set python_dir = '/srv/salt/prod/ssl_certs/files/' %}

{# To run: #}
{# sudo salt 'dev-salt1' state.sls ssl_certs.list_certs pillar="{'pod_config':'sym-dev14-dev-chat-glb-1'}" saltenv=dev #}

list_certs_step1:
  cmd.run:
    - name: |
            echo "pod_config:     {{ pod_config }}"
            echo "AWS PROFILE:    {{ aws_profile }}"
            echo "AWS REGION:     {{ region }}"

list_certs_step2:
  cmd.run:
    - name: python certs.py --action {{ action }} --profile_name {{ aws_profile }} --region_name {{ region }}
    - cwd: {{ python_dir }}
