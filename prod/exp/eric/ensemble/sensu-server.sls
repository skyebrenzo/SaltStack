exp_eric_ensemble_sensu_server_ensemble_json:
   file.managed:
     - name: /etc/sensu/conf.d/ensemble.json
     - source: salt://monitor-server/files/ensemble.json
     - user: root
     - group: root
     - mode: 0644
     - listen_in:
        - service: sensu-server
        - service: sensu-api

exp_eric_ensemble_sensu_server_running:
  service.running:
    - name: sensu-server
    - enable: True
    - restart: True


exp_eric_ensemble_sensu_api_running:
  service.running:
    - name: sensu-api
    - enable: True
    - restart: True
