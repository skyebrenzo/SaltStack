{% from 'mongodb_atlas/config.sls' import mongodb_atlas_active %}
{% from 'common/env_vars.sls' import pod_defaults, db_cert_upgrade, pod_config %}
{% set gke_migrated = salt['pillar.get'](pod_config + ':gke_migrated', False) %}
include:
  - monitor.client.sensu.utils.silence
  - symphony.refresh_pillar
  {% if db_cert_upgrade %}
  - pod.stop
  - tomcat.force_stop
  - pod.force_stop
  - pod.start_db_services
  {% else %}
  - symphony.stop
  - symphony.force_stop
  {% endif %}
  - symphony.uninstall
  - common.repo
  - symphony.install
  - zk.config_gen2
  - zk.rm_symphony
  - zk.config_load
  - tomcat.config
  - tomcat.creds
  - webrtc.config
  - release.client_event_logging.config
  {% if mongodb_atlas_active == True %}
  - mongodb_atlas.release.mongo_scripts
  - mongodb_atlas.check_schema_ver
  {% else %}
  - release.mongo_scripts
  - mongo.check_schema_ver
  {% endif %}
  {% if salt['pillar.get'](pod_defaults + ':bigtable_enabled', False) == False %}
  - release.hbase_scripts
  {% endif %}
  - release.zk_config_add_hz_map_override
  - symphony.cecs
  {% if not gke_migrated %}
  - xpod
  {% endif %}
  - security.perms
  - solr.config_schema
  - solr.config_zk
  - solr.core_reload
  {% if not gke_migrated %}
  - nginx
  - symphony.start
  {% endif %}
  - monitor.client.sensu
  - logrotate
  - infra.services.foxpass.client.config
  - elk.logstash
  - monitor.client.sensu.utils.silence-5min
  - monitor.client.sensu.utils.enable_checks_after_upgrade
