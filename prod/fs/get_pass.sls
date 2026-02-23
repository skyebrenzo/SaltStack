{% from 'common/env_vars.sls' import cloud_provider %}
{% from 'fs/cryptsetup2.sls' import cryptsetup_pw %}

{% if cryptsetup_pw == '' %}
fs_get_pass_cryptsetup_pw_not_defined:
  test.fail_without_changes:
    - name: 'disk_encryption_key not found in cryptsetup or pod pillar. Also, be sure pod_name grain is set correctly'
{% else %}
fs_get_pass_cryptsetup_pw_echo:
  cmd.run:
    - name: echo 'cryptsetup_pw {{ cryptsetup_pw }}'
{% endif %}

