{% from 'common/env_vars.sls' import pod_defaults,pod_config %}

{% set java_pkg = salt['pillar.get'](pod_defaults + ':java_pkg', 'java-1.8.0-oraclejdk') %}
{% set java_pkg = salt['pillar.get'](pod_config + ':java_pkg', java_pkg) %}
{% set java_pkg = salt['grains.get']('java_pkg', java_pkg) %}

{% set java_vers = salt['pillar.get'](pod_defaults + ':java_vers', '20160317:1.8.0.73*') %}
{% set java_vers = salt['pillar.get'](pod_config + ':java_vers', java_vers) %}
{% set java_vers = salt['grains.get']('java_vers', java_vers) %}

{% set java_home = salt['pillar.get'](pod_defaults + ':java_home', '/usr/java/jdk1.8.0_73') %}
{% set java_home = salt['pillar.get'](pod_config + ':java_home', java_home) %}
{% set java_home = salt['grains.get']('java_home', java_home) %}

java_vers_test1:
  cmd.run:
    - name: echo java_pkg {{ java_pkg }}

java_vers_test2:
  cmd.run:
    - name: echo java_vers {{ java_vers }}

java_vers_test3:
  cmd.run:
    - name: echo java_home {{ java_home }}

