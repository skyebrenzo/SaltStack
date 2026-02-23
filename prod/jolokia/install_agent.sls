{% from 'common/env_vars.sls' import user,group %}
{% from 'common/jolokia.sls' import jolokia_jar, jolokia_ver -%}

jolokia_agent_install:
  pkg.installed:
    - name: jolokia_agent
    - version: {{ jolokia_ver }}
    - fromrepo: symphony_es_monitoring_tools

jolokia_jar_permissions:
  file.managed:
    - name: {{ jolokia_jar }}
    - user: {{ user }}
    - group: {{ group }}
    - mode: 644

symphony_install_jolokia:
  pkg.latest:
    - fromrepo: symphony_es_monitoring_tools
    - pkgs:
      - jolokia