{% set pod_config = salt['pillar.get']('pod_config') %}
{% set action = 'new' %}
{% set vanity_name = salt['pillar.get'](pod_config + ':vanity_name', '') %}
{% set common_name = vanity_name + '.symphony.com' %}
{% set cert_count = salt['pillar.get'](pod_config + ':cert_count', '') %}
{% set python_dir = '/srv/salt/prod/ssl_certs/files/' %}
{% set certs_base_dir = '/data/salt/_a_binaries/certs/' %}
{% set out_dir = certs_base_dir + pod_config + '/' ~ cert_count + '/' %}
{% set filename_root = pod_config + '-' ~ cert_count %}
{% set csr_file = filename_root + '-csr.pem' %}
{% set key_file = filename_root + '-key.pem' %}
{% set order_id_file = filename_root + '-order_id.txt' %}
{% set user = 'centos' %}
{% set group = 'devops' %}

{# To run: #}
{# sudo salt 'dev-salt1' state.sls ssl_certs.new pillar="{'pod_config':'sym-dev14-dev-chat-glb-1'}" saltenv=dev #}

new_step1:
  cmd.run:
    - name: |
            echo "action:          {{ action }}"
            echo "pod_config:      {{ pod_config }}"
            echo "vanity_name:     {{ vanity_name }}"
            echo "common_name:     {{ common_name }}"
            echo "cert_count:      {{ cert_count }}"
            echo "out_dir:         {{ out_dir }}"
            echo "filename_root:   {{ filename_root }}"
            echo "csr_file:        {{ csr_file }}"
            echo "key_file:        {{ key_file }}"
            echo "order_id_file:   {{ order_id_file }}"

new_step2:
  file.directory:
    - name: {{ out_dir }}
    - user: {{ user }}
    - group: {{ group }}
    - dir_mode: 770
    - file_mode: 660
    - makedirs: True

new_step3:
  cmd.run:
    - name: python certs.py --action {{ action }} --common_name {{ common_name }} --out_dir {{ out_dir }} --filename_root {{ filename_root }}
    - cwd: {{ python_dir }}

new_step4:
  file.managed:
    - name: {{ out_dir }}{{ order_id_file }}
    - user: {{ user }}
    - group: {{ group }}
    - mode: 660
    - makedirs: False
    - replace: False
    - create: False

new_step5:
  file.managed:
    - name: {{ out_dir }}{{ csr_file }}
    - user: {{ user }}
    - group: {{ group }}
    - mode: 660
    - makedirs: False
    - replace: False
    - create: False

new_step6:
  file.managed:
    - name: {{ out_dir }}{{ key_file }}
    - user: {{ user }}
    - group: {{ group }}
    - mode: 660
    - makedirs: False
    - replace: False
    - create: False
