{% from 'common/env_vars.sls' import env, pod_config -%}

{% set user = 'root' -%}
{% set group = 'devops' -%}
{% set git_key_path = 'salt://_a_binaries/git' -%}
{% set secure_data_location = '/data/salt/_a_binaries' -%}
{% set terraform_location = secure_data_location + '/terraform' -%}

{% set git_user_id = salt['pillar.get'](pod_config + ':git_pillar_sync:git_aws_id') %}

{% if env == 'dev' -%}
  {% set terraform_env = 'dev' -%}
  {% set aws_repo_name = 'dev_aws_data' -%}
  {% set gcp_repo_name = 'dev_gce_data' -%}
{% elif env == 'qa' %}
  {% set terraform_env = 'qa' -%}
  {% set aws_repo_name = 'qa_aws_data' -%}
  {% set gcp_repo_name = 'qa_gce_data' -%}
{% elif env == 'stage' -%}
    {% set terraform_env = 'stage' -%}
    {% set aws_repo_name = 'stage_aws_data' -%}
    {% set gcp_repo_name = 'stage_gce_data' -%}
{% elif env == 'uat' -%}
    {% set terraform_env = 'uat' -%}
    {% set aws_repo_name = 'uat_aws_data' -%}
    {% set gcp_repo_name = 'uat_gce_data' -%}
{% elif env == 'prod' -%}
  {% set terraform_env = 'prod' -%}
  {% set aws_repo_name = 'prod_aws_data' -%}
  {% set gcp_repo_name = 'prod_gce_data' -%}
{% endif -%}

