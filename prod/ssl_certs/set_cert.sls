{% set pod_config = salt['pillar.get']('pod_config') %}
{% set action = 'set_cert' %}
{% set vanity_name = salt['pillar.get'](pod_config + ':vanity_name', '') %}
{% set aws_profile = salt['pillar.get'](pod_config + ':AWS_PROFILE','')  %}
{% set region = salt['pillar.get'](pod_config + ':REGION', '') %}
{% set elb_external = salt['pillar.get'](pod_config + ':ELB_EXTERNAL', '') %}
{% set elb_internal = salt['pillar.get'](pod_config + ':ELB_INTERNAL', '') %}
{% set cert_count = salt['pillar.get'](pod_config + ':cert_count', '') %}
{% set python_dir = '/srv/salt/prod/ssl_certs/files/' %}
{% set filename_root = pod_config + '-' ~ cert_count %}
{% set cert_name = salt['pillar.get']('cert_name', '') %}
{% if cert_name == '' %}
{% set cert_name = filename_root %}
{% endif %}

{# To run: #}
{# sudo salt 'dev-salt1' state.sls ssl_certs.set_cert pillar="{'pod_config':'sym-dev14-dev-chat-glb-1'}" saltenv=dev #}
{# sudo salt 'dev-salt1' state.sls ssl_certs.set_cert pillar="{'pod_config':'sym-dev14-dev-chat-glb-1', 'cert_name':'2015-09-24-symphony-ssl'}" saltenv=dev #}

set_cert_step1:
  cmd.run:
    - name: |
            echo "action:             {{ action }}"
            echo "pod_config:         {{ pod_config }}"
            echo "vanity_name:        {{ vanity_name }}"
            echo "cert_count:         {{ cert_count }}"
            echo "filename_root:      {{ filename_root }}"
            echo "cert_name:          {{ cert_name }}"
            echo "AWS PROFILE:        {{ aws_profile }}"
            echo "AWS REGION:         {{ region }}"
            echo "AWS ELB EXTERNAL:   {{ elb_external }}"
            echo "AWS ELB INTERNAL:   {{ elb_internal }}"

set_cert_step2:
  cmd.run:
    - name: python certs.py --action {{ action }} --profile_name {{ aws_profile }} --region_name {{ region }} --lb_name {{ elb_external }} --cert_name {{ cert_name }}
    - cwd: {{ python_dir }}

set_cert_step3:
  cmd.run:
    - name: python certs.py --action {{ action }} --profile_name {{ aws_profile }} --region_name {{ region }} --lb_name {{ elb_internal }} --cert_name {{ cert_name }}
    - cwd: {{ python_dir }}
