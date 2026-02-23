{% from 'common/env_vars.sls' import stype %}

{% set init_cecs_keys = salt['grains.get']('init_cecs_keys', False) %}

{% if stype == 'sftp' or 'sftp' in stype %}

{% if init_cecs_keys %}

cecs_init_keys_rm_last:
  cmd.run:
    - name: cd /opt/tomcat; rm -rf symphony_cecs.last

cecs_init_keys_mv_last:
  cmd.run:
    - name: cd /opt/tomcat; mv symphony_cecs symphony_cecs.last

{% endif %}

{# we only run this initialization once, so clear this grain after running this state #}
cecs_init_keys_clear_flag:
  grains.present:
    - name: init_cecs_keys
    - value: False

{% endif %}

