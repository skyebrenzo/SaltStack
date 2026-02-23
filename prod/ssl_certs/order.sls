{% set pod_config = salt['pillar.get']('pod_config') %}
{% set action = 'order' %}
{% set cert_count = salt['pillar.get'](pod_config + ':cert_count', '') %}
{% set python_dir = '/srv/salt/prod/ssl_certs/files/' %}
{% set certs_base_dir = '/data/salt/_a_binaries/certs/' %}
{% set out_dir = certs_base_dir + pod_config + '/' ~ cert_count + '/' %}
{% set filename_root = pod_config + '-' ~ cert_count %}
{% set order_info_file = filename_root + '-order_info.txt' %}
{% set cert_order_id = salt['pillar.get'](pod_config + ':cert_order_id', '') %}
{% set user = 'centos' %}
{% set group = 'devops' %}

{# To run: #}
{# sudo salt 'dev-salt1' state.sls ssl_certs.order pillar="{'pod_config':'sym-dev14-dev-chat-glb-1'}" saltenv=dev #}
{# sudo salt 'dev-salt1' state.sls ssl_certs.order pillar="{'pod_config':'sym-dev14-dev-chat-glb-1', 'cert_order_id':'875919'}" saltenv=dev #}

order_step1:
  cmd.run:
    - name: |
            echo "pod_config:      {{ pod_config }}"
            echo "cert_order_id:   {{ cert_order_id }}"

order_step2:
  cmd.run:
    - name: python certs.py --action {{ action }} --order_id {{ cert_order_id }} --out_dir {{ out_dir }} --filename_root {{ filename_root }}
    - cwd: {{ python_dir }}

order_step3:
  file.managed:
    - name: {{ out_dir }}{{ order_info_file }}
    - user: {{ user }}
    - group: {{ group }}
    - mode: 660
    - makedirs: False
    - replace: False
    - create: False

