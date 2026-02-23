{% set allinone = salt['grains.get']('allinone', 'True') %}

kibana_user:
  user.present:
    - name: kibana
    - shell: /sbin/nologin
    - gid_from_name: True

kibana_config:
  file.managed:
    - name: /data/kibana/config/kibana.yml
    - source: salt://elk/kibana/files/kibana_config.yml
    - user: kibana
    - group: kibana
    - template: jinja

kibana_service:
  service.running:
    - name: kibana
    - enable: False
    - full_restart: True


#run automated create-index-template if an update or a modification to the kibana index occurred
#include:
# - elk.kibana.add_index_settings  
