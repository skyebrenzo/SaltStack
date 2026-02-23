{#  TODO: add output for the ssh key used for salt -#}
{% from 'common/env_vars.sls' import stype -%}
{% if stype == 'salt-master' or 'salt-master' in stype %}
{% from 'infra/git/common/inc.sls' import terraform_location, terraform_env -%}

terraform_output:
  cmd.run:
  - name: /data/bin/terraform output
  - cwd: {{ terraform_location }}
  - env:
    - HOME: /root

{%  endif -%}