{% set splunk_type = 'universal-forwarder' %}

{% import 'splunk/lib/vars.sls' as vars with context %}
{% from 'common/env_vars.sls' import stype %}

{{ vars.splunk_path }}/setfacl.sh:
  file.managed:
    - source: salt://splunk/lib/files/setfacl.sh.jinja
    - makedirs: True
    - user: {{ vars.splunk_system_user }}
    - group: {{ vars.splunk_system_group }}
    - mode: 0750
    - template: jinja

set_file_acl:
  cmd.run:
    - name: {{ vars.splunk_path }}/setfacl.sh

