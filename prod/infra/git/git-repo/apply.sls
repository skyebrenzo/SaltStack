{% from 'common/env_vars.sls' import stype -%}
{% if stype == 'salt-master' or 'salt-master' in stype %}
{% from 'infra/git/common/inc.sls' import terraform_location, terraform_env -%}

{# run terraform -#}
terraform_apply:
  cmd.run:
  - name: /data/bin/terraform apply -var-file={{ terraform_location }}/var_{{ terraform_env }}.tfvars
  - cwd: {{ terraform_location }}
  - env:
    - HOME: /root

{% endif -%}