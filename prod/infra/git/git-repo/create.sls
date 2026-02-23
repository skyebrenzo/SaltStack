{% from 'common/env_vars.sls' import stype -%}
{% if stype == 'salt-master' or 'salt-master' in stype %}
{% from 'infra/git/common/inc.sls' import terraform_location, user, group -%}

iggf_install_terraform:
  archive.extracted:
  - name: /data/bin
  - source: salt://infra/git/git-repo/files/terraform_0.9.8_linux_amd64.zip
  - enforce_toplevel: false
  - user: {{ user }}
  - group: {{ group }}

{# create terraform directory -#}
create_terraform_dir:
  file.directory:
  - name: {{ terraform_location }}
  - makedirs: True
  - user: {{ user }}
  - group: {{ group }}

{# generate terraform files -#}
igg_copy_config_files:
  file.recurse:
  - name: {{ terraform_location }}
  - source: salt://infra/git/git-repo/templates
  - include_pat: '*.tf'
  - user: {{ user }}
  - group: {{ group }}
  - file_mode: 0644
  - dir_mode: 0755

{# generate terraform files -#}
igg_copy_variable_files:
  file.recurse:
  - name: {{ terraform_location }}
  - source: salt://infra/git/git-repo/templates
  - include_pat: '*.tfvars'
  - user: {{ user }}
  - group: {{ group }}
  - file_mode: 0644
  - dir_mode: 0755

{% endif -%}
