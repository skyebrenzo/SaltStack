{% from 'common/env_vars.sls' import stype with context %}

{% if stype == 'logstash' or 'logstash' in stype %}

include:
  - security.perms.logstash

logstash_start:
  service.running:
    - name: logstash
    - enable: False
    - require:
      - sls: security.perms.logstash

{% endif %}
