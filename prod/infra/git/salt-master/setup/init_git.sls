{% from 'common/env_vars.sls' import cloud_provider -%}
{% from 'infra/git/common/inc.sls' import secure_data_location, aws_repo_name, gcp_repo_name -%}
{% if cloud_provider == 'gce' -%}
  {% set repo_name = gcp_repo_name -%}
{% else -%}
  {% set repo_name = aws_repo_name -%}
{% endif -%}

infra_git_sm_setup_git_init:
  cmd.run:
  - name: git init
  - cwd: {{ secure_data_location }}

infra_git_sm_add_remove_aws:
  cmd.run:
  - name: git remote add aws ssh://git-codecommit.us-east-1.amazonaws.com/v1/repos/{{ repo_name }}
  - cwd: {{ secure_data_location }}



