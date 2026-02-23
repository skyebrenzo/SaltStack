{% from 'common/env_vars.sls' import env,pod_defaults,pod_config %}

{% set rpm_webapp_prefix = 'symphony-shared-' %}
{% set rpm_webclient_prefix = 'symphony-fe-' %}

{% set tomcat_systemd_limit_nproc = salt['pillar.get'](pod_defaults +  ':tomcat_systemd_limit_nproc') %}
{% set tomcat_systemd_limit_nproc = salt['pillar.get'](pod_config + ':tomcat_systemd_limit_nproc', tomcat_systemd_limit_nproc) %}

{% set tomcat_systemd_restart = salt['pillar.get'](pod_config + ':tomcat_systemd_restart', '') %}
