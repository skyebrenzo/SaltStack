{% from 'common/env_vars.sls' import pod_region_short %}

{% set pod = "jjptest" %}


{% set foo_pw = salt['pillar.get']('symphony:keystore_pw:tomcat', 'no pw') -%}
{% set foo_infra_key = salt['pillar.get']('salt-aws-dev-east-infra:keyid', 'no key') -%}
{% set foo_pod = salt['pillar.get']('pod', 'no pod') -%}

{% set foo_test = salt['pillar.get']('test:test_string', 'no test string') -%}

cloud_test_starting:
  cmd.run:
    - name: "echo starting..."

cloud_test_foo:
  cmd.run:
    - name: "echo foo {{ saltenv }}..."


cloud_test_foo2:
  cmd.run:
    - name: "echo foo_pw {{ foo_pw }}..."

cloud_test_foo3:
  cmd.run:
    - name: "echo foo_infra_key {{ foo_infra_key }}..."

cloud_test_foo4:
  cmd.run:
    - name: "echo foo_pod {{ foo_pod }}..."

cloud_test_foo5:
  cmd.run:
    - name: "echo foo_pod {{ foo_test }}..."

cloud_test_keygen:
  cmd.run:
    - name: ssh-keygen -f /tmp/{{ pod }}-rsa
    - unless: test -e /tmp/{{ pod }}-rsa

cloud_test_stopping:
  cmd.run:
    - name: "echo stopping..."

