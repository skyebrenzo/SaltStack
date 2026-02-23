{% from 'common/env_vars.sls' import stype,pod_config  %}
{% set java_home = '/usr/lib/jvm/java' %}
{% set topology = salt['pillar.get'](pod_config + ':topology') %}

{% if topology in ['ca_1x1','1m','allinone'] or 'hazelcast' in stype %}
set_cap_net_raw:
  cmd.run:
    - name: setcap cap_net_raw=+ep {{ java_home }}/bin/java

ld_so_conf_d:
  cmd.run:
     - name: echo "{{ java_home }}/lib/amd64/jli/" >> /etc/ld.so.conf.d/java.conf && ldconfig
     - unless: grep "{{ java_home }}/lib/amd64/jli/" /etc/ld.so.conf.d/java.conf

{% endif %}