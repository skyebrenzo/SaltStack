
{% set short1 = salt['pillar.get']('aws_info:regions:us-east-1:short_name') %}
{% set short2 = salt['pillar.get']('aws_info:regions:us-west-2:short_name') %}
{% set short3 = salt['pillar.get']('aws_info:regions:eu-west-1:short_name') %}
{% set short4 = salt['pillar.get']('aws_info:regions:ap-southeast-1:short_name') %}

test2_short1:
  cmd.run:
    - name: echo short1 {{ short1 }}

test2_short2:
  cmd.run:
    - name: echo short2 {{ short2 }}

test2_short3:
  cmd.run:
    - name: echo short3 {{ short3 }}

test2_short4:
  cmd.run:
    - name: echo short4 {{ short4 }}

