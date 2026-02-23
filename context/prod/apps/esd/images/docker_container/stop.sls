
apps_esd_images-docker-stop:
  docker_container.stopped:
    - names:
      - esd_nginx
      - esd_dashboard
      - esd_puller
      - esd_collector
      - esd_logstash_logs
    - error_on_absent: False