{% from 'common/env_vars.sls' import pod_defaults,pod_config,client_short,pod_name -%}

{% set sensu_pw = salt['pillar.get'](pod_config + ':sensu_pw', 'no_password') -%}
{% set sensu_api_pw = salt['pillar.get'](pod_config + ':sensu_api_pw', 'no_password') -%}

{% set aws_access_key = salt['pillar.get'](pod_config + ':' + pod_name + '-infra-tools:access_key') %}
{% if not aws_access_key %}
{% set aws_access_key = salt['pillar.get'](pod_config + ':' + client_short + '-infra-tools:access_key') %}
{% endif %}

{% set aws_secret_access_key = salt['pillar.get'](pod_config + ':' + pod_name + '-infra-tools:secret_access_key') %}
{% if not aws_secret_access_key %}
{% set aws_secret_access_key = salt['pillar.get'](pod_config + ':' + client_short + '-infra-tools:secret_access_key') %}
{% endif %}

#test.out1:
#  cmd.run:
#    - name: echo "sensu_pw_key:"" /{/{ sensu_pw_key /}/}"

test.out2:
  cmd.run:
    - name: echo "sensu_pw:"" {{ sensu_pw }}"

#test.out3:
#  cmd.run:
#    - name: echo "sensu_api_pw_key:"" /{/{ sensu_api_pw_key /}/}"

test.out4:
  cmd.run:
    - name: echo "sensu_api_pw:"" {{ sensu_api_pw }}"

#test.out5:
#  cmd.run:
#    - name: echo "boto_pw_key:"" /{/{ boto_pw_key /}/}"

test.out6:
  cmd.run:
    - name: echo "aws_access_key:"" {{ aws_access_key }}"

test.out7:
  cmd.run:
    - name: echo "aws_secret_access_key:"" {{ aws_secret_access_key }}"
