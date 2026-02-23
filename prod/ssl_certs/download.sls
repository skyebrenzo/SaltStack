{% set pod_config = salt['pillar.get']('pod_config') %}
{% set action = 'download' %}
{% set cert_count = salt['pillar.get'](pod_config + ':cert_count', '') %}
{% set python_dir = '/srv/salt/prod/ssl_certs/files/' %}
{% set certs_base_dir = '/data/salt/_a_binaries/certs/' %}
{% set out_dir = certs_base_dir + pod_config + '/' ~ cert_count + '/' %}
{% set filename_root = pod_config + '-' ~ cert_count %}
{% set public_file = filename_root + '-certificate.pem' %}
{% set interm_file = filename_root + '-intermediate.pem' %}
{% set root_file = filename_root + '-root.pem' %}
{% set serial_file = filename_root + '-serial.txt' %}
{% set pkcs7_file = filename_root + '-all.p7b' %}
{% set order_id = salt['pillar.get'](pod_config + ':cert_order_id', '') %}
{% set user = 'centos' %}
{% set group = 'devops' %}

{# To run: #}
{# sudo salt 'dev-salt1' state.sls ssl_certs.download pillar="{'pod_config':'sym-dev14-dev-chat-glb-1'}" saltenv=dev #}

gen_csr_step1:
  cmd.run:
    - name: |
            echo "action:          {{ action }}"
            echo "pod_config:      {{ pod_config }}"
            echo "cert_count:      {{ cert_count }}"
            echo "out_dir:         {{ out_dir }}"
            echo "filename_root:   {{ filename_root }}"
            echo "public_file:     {{ public_file }}"
            echo "interm_file:     {{ interm_file }}"
            echo "root_file:       {{ root_file }}"
            echo "serial_file:     {{ serial_file }}"
            echo "pkcs7_file:      {{ pkcs7_file }}"

gen_csr_step2:
  file.directory:
    - name: {{ out_dir }}
    - user: {{ user }}
    - group: {{ group }}
    - dir_mode: 770
    - file_mode: 660
    - makedirs: True

gen_csr_step3:
  cmd.run:
    - name: python certs.py --action {{ action }} --order_id {{ order_id }} --out_dir {{ out_dir }} --filename_root {{ filename_root }}
    - cwd: {{ python_dir }}

gen_csr_step4:
  file.managed:
    - name: {{ out_dir }}{{ public_file }}
    - user: {{ user }}
    - group: {{ group }}
    - mode: 660
    - makedirs: False
    - replace: False
    - create: False

gen_csr_step5:
  file.managed:
    - name: {{ out_dir }}{{ interm_file }}
    - user: {{ user }}
    - group: {{ group }}
    - mode: 660
    - makedirs: False
    - replace: False
    - create: False

gen_csr_step6:
  file.managed:
    - name: {{ out_dir }}{{ root_file }}
    - user: {{ user }}
    - group: {{ group }}
    - mode: 660
    - makedirs: False
    - replace: False
    - create: False

gen_csr_step7:
  file.managed:
    - name: {{ out_dir }}{{ serial_file }}
    - user: {{ user }}
    - group: {{ group }}
    - mode: 660
    - makedirs: False
    - replace: False
    - create: False

gen_csr_step8:
  file.managed:
    - name: {{ out_dir }}{{ pkcs7_file }}
    - user: {{ user }}
    - group: {{ group }}
    - mode: 660
    - makedirs: False
    - replace: False
    - create: False

