{% from 'common/env_vars.sls' import env,pod_name,hostname,domain,
                                     pod_defaults,pod_config,stype %}

{% set tomcat_conf_dir = '/data/tomcat/config' %}
{% set wenger_conf_dir = '/data/utils/conf' %}

{% set hsm_type = salt['pillar.get'](pod_defaults + ':hsm_type', '') %}
{% set hsm_type = salt['pillar.get'](pod_config + ':hsm_type', hsm_type) %}
{% set hsm_type = salt['grains.get']('hsm_type', hsm_type) %}

{% set hsm_keystore = pod_name + '-hsm.jck' %}

{% if stype == 'tomcat' or 'tomcat' in stype %}
{% if hsm_type == 'default' %} #{
{### install default jck file from tomcat rpm ############################################}
symphony_install_default_softhsm:
  cmd.run:
    - name: cp {{ tomcat_conf_dir }}/hsm.jck {{ tomcat_conf_dir }}/{{ hsm_keystore }}
    - runas: tomcat

symphony_install_default_softhsm_legacy:
  cmd.run:
    - name: cp {{ tomcat_conf_dir }}/hsm.jck {{ wenger_conf_dir }}/hsm.jck

symphony_install_default_softhsm_wenger:
  cmd.run:
    - name: cp {{ tomcat_conf_dir }}/hsm.jck {{ wenger_conf_dir }}/{{ hsm_keystore }}

{% else %}
{### install standard pre-generated jck file from salt ###########################################}
symphony_install_softhsm_legacy:
  file.managed:
    - name: {{ tomcat_conf_dir }}/hsm.jck
    - source: salt://_a_binaries/hsm/{{ pod_name }}/{{ pod_name }}-hsm.jck
    - user: tomcat
    - group: tomcat

symphony_install_softhsm:
  file.managed:
    - name: {{ tomcat_conf_dir }}/{{ hsm_keystore }}
    - source: salt://_a_binaries/hsm/{{ pod_name }}/{{ pod_name }}-hsm.jck
    - user: tomcat
    - group: tomcat
    - replace: False

symphony_install_softhsm_wenger_legacy:
  cmd.run:
    - name: cp -p {{ tomcat_conf_dir }}/{{ hsm_keystore }} {{ wenger_conf_dir }}/hsm.jck

symphony_install_softhsm_wenger:
  cmd.run:
    - name: cp -p {{ tomcat_conf_dir }}/{{ hsm_keystore }} {{ wenger_conf_dir }}/{{ hsm_keystore }}

{% endif %} #}
{% endif %}
