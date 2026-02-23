{% from 'common/env_vars.sls' import hostname,eth_interface,domain with context %}

common_hostname_echo1:
  cmd.run:
    - name: echo "hostname:"" {{ hostname }}"

common_hostname_echo2:
  cmd.run:
    - name: echo "domain:"" {{ domain }}"

common_hostname_disable_dhcp_gce:
  file.absent:
    - name: /etc/dhcp/dhclient.d/gce.sh

common_hostname_disable_dhcp_google_hostnamee:
  file.absent:
    - name: /etc/dhcp/dhclient.d/google_hostname.sh

{% if eth_interface == True %}
hostname_system:
  network.system:
  - hostname: {{ hostname }}.{{ domain }}
  - nozeroconf: True
  - apply_hostname: True
  - Enabled: True
{% endif %}

hostname_cmd:
  cmd.run:
    - name: hostname {{ hostname }}.{{ domain }}

hostname_hosts:
  file.managed:
    - name: /etc/hostname
    - user: root
    - group: root
    - mode: 644
    - contents: {{ hostname }}.{{ domain }}

common_sysctl_hostname:
  file.replace:
    - name: /etc/sysctl.conf
    - pattern: ^kernel.hostname.*$
    - repl: kernel.hostname = {{ hostname }}.{{ domain }}

{% if grains['osfinger'] == "CentOS Linux-7" %}

hostname_cloud_set_hostname:
  file.replace:
    - name: /etc/cloud/cloud.cfg
    - pattern: set_hostname
    - repl: # set_hostname
    - onlyif: test -f /etc/cloud/cloud.cfg

hostname_cloud_update_hostname:
  file.replace:
    - name: /etc/cloud/cloud.cfg
    - pattern: update_hostname
    - repl: # update_hostname
    - onlyif: test -f /etc/cloud/cloud.cfg

{% endif %}

