{# script to sync data directory and git -#}
{% from 'common/env_vars.sls' import stype -%}
{% if stype == 'salt-master' or 'salt-master' in stype %}

{% from 'infra/git/common/inc.sls' import user,group,git_key_path,git_user_id -%}
{% from 'infra/git/common/inc.sls' import secure_data_location -%}

copy_git_private_key:
  file.managed:
   - name: /root/.ssh/gitid_rsa
   - source: {{ git_key_path }}/gitid_rsa
   - makedirs: True
   - user: {{ user }}
   - group: {{ group }}
   - mode: 0600

copy_git_public_key:
  file.managed:
   - name: /root/.ssh/gitid_rsa.pub
   - source: {{ git_key_path }}/gitid_rsa.pub
   - makedirs: True
   - user: {{ user }}
   - group: {{ group }}
   - mode: 0600

inf_git_sm_setup_ssh:
  file.replace:
  - name: /root/.ssh/config
  - pattern: |
      Host git-codecommit.*.amazonaws.com
        User \w+
        IdentityFile ~/.ssh/gitid_rsa
  - repl: |
      Host git-codecommit.*.amazonaws.com
        User {{ git_user_id }}
        IdentityFile ~/.ssh/gitid_rsa
  - prepend_if_not_found: true

infra_git_sm_setup_git_fetch_aws:
  cmd.run:
  - name: git fetch aws
  - cwd: {{ secure_data_location }}
{% endif %}
