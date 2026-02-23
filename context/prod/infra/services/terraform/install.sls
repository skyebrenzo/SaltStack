# ===================================================================================
# Install Terraform
# ===================================================================================

# ===================================================================================
# Pull in version
# ===================================================================================
{% from 'infra/common/versions.sls' import terraform_version %}

terraform_install_echo_terraform_version:
  cmd.run:
    - name: echo 'terraform_version' {{ terraform_version }}

{% set user  = 'root' %}
{% set group = 'root' %}

# ===================================================================================
# Download Terraform zip
#
# Note on Breaking Idempotency but maintaining it in spirit:
# backups flag will move any existing binary to .1, allowing wget to download a new copy, making this state idempotent assuming downloaded binary is the same
# without the flag, it downloads the latest into .1...leaving some 'old' copy to be operated on by the states (bad)
# with the flag, the currently downloaded binary is the one that is targeted by the states (good).
# if the binary is the same, downstream actions will be 'no ops' - so idempotency will be maintained
# ===================================================================================
terraform_install_download:
  cmd.run:
    - name: 'wget --backups=1 --no-cookies --no-check-certificate "https://releases.hashicorp.com/terraform/{{terraform_version}}/terraform_{{terraform_version}}_linux_amd64.zip"'
    - cwd: /tmp

terraform_install_install:
  cmd.run:
    - name: unzip -o terraform_{{terraform_version}}_linux_amd64.zip
    - cwd: /tmp

terraform_install_mv:
  file.managed:
    - name: /usr/local/bin/terraform
    - source: /tmp/terraform
    - user: {{ user }}
    - group: {{ group }}
    - mode: 770

