{% from 'common/env_vars.sls' import stype -%}
{% if stype == 'logstash' or 'logstash' in stype -%}

{% set user = pillar['elk']['master']['logstash']['user'] -%}
{% set group = pillar['elk']['master']['logstash']['group'] -%}

{#
  patch to disable posting to sensu from logstash. we're just dropping in an empty file here to
  make sure we dont get errors until we patch logstash
-#}

remove_ability_to_chat_to_sensu:
  file.managed:
    - name: /opt/logstash/bin/httppost.sh
    - source: salt://elk/alerts/files/httppost.sh
    - user: {{ user }}
    - group: {{ group }}
    - mode: 0750

{%  endif  -%}
