{% set user = pillar['ensemble']['proxy']['user'] %}
{% set group = pillar['ensemble']['proxy']['group'] %}
{% set install_dir = pillar['ensemble']['proxy']['install_dir'] %}
{% set fs_file_max = pillar['ensemble']['proxy']['fs_file_max'] %}

ensemble_proxy_etc_host_ipv6_localhost_comment_out:
  file.comment:
    - name: /etc/hosts
    - regex: '^::1\s+.*localhost6.localdomain6'

ensemble_proxy_vm_swappiness:
  sysctl.present:
    - name: vm.swappiness
    - value: 0

ensemble_proxy_fs_file_max:
  sysctl.present:
    - name: fs.file-max
    - value: {{ fs_file_max }}

ensemble_proxy_pkg_install:
  pkg.installed:
    - name: unboundid-proxy
    - fromrepo: symphony_services

ensemble_proxy_user:
  user.present:
    - name: {{ user }}
    - shell: /sbin/nologin
    - gid_from_name: True

ensemble_proxy_num_file_descriptors:
  file.managed:
    - name: {{ install_dir }}/config/num-file-descriptors
    - source: salt://ensemble/proxy/files/num-file-descriptors
    - user: {{ user }}
    - group: {{ group }}
    - mode: 640
    - template: jinja
    - defaults:
        num_file_descriptors: {{ fs_file_max }}
