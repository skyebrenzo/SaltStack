ensemble_rapi_start:
  service.running:
    - name: markit-directory-api
    - enable: True
    - restart: True
