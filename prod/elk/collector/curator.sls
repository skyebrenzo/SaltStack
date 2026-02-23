{% from 'common/env_vars.sls' import env,stype,os,hostname,domain,
                                     pod_region,pod_name,repo_base_url,
                                     allinone,allinone_ha,
                                     pod_defaults,pod_config,client_short,
                                     cloud_provider  %}

{% set user = pillar['elk']['master']['logstash']['user'] %}
{% set group = pillar['elk']['master']['logstash']['group'] %}
{% from 'elk/collector/inc.sls' import logstashv2_sqs_key,logstashv2_sqs_token %}

{% set curator_cloud_url = salt['pillar.get'](pod_defaults + ':curator_cloud_url') %}


elk_logstash_log_dir:
  file.directory:
    - name: /data/curator
    - user: {{ user }}
    - group: {{ group }}
    - dir_mode: 0750
    - recurse:
      - user
      - group

elk_logstash_curator_config:
  file.managed:
   - name: /data/curator/curator.yml
   - source: salt://elk/collector/files/curator.yml
   - group: logstash
   - mode: 640
   - template: jinja
   - defaults:
       log_dir: /data/curator/
       curator_cloud_url: {{ curator_cloud_url }}
       region: {{ pod_region }}
       env: {{ env }}

elk_logstash_curator_logrotate:
  file.managed:
   - name: /etc/logrotate.d/curator
   - source: salt://elk/collector/files/curator.logrotate
   - group: logstash
   - mode: 640
   - template: jinja


elk_logstash_curator_instant_config:
  file.managed:
   - name: /data/curator/curator_instant_cleanup.yml
   - source: salt://elk/collector/files/curator_instant_cleanup.yml
   - group: logstash
   - mode: 640
   - template: jinja

elk_logstash_curator_action_config:
  file.managed:
   - name: /data/curator/curator_actions.yml
   - source: salt://elk/collector/files/curator_actions.yml
   - group: logstash
   - mode: 640
   - template: jinja


elk_logstash_curator_nginx_action_config:
  file.managed:
   - name: /data/curator/curator_bulk_nginx_actions.yml
   - source: salt://elk/collector/files/curator_bulk_nginx_actions.yml
   - group: logstash
   - mode: 640
   - template: jinja


elk_logstash_curator_xpod_action_config:
  file.managed:
   - name: /data/curator/curator_bulk_xpod_actions.yml
   - source: salt://elk/collector/files/curator_bulk_xpod_actions.yml
   - group: logstash
   - mode: 640
   - template: jinja

elk_logstash_curator_cron:
  cron.present:
    - name: "curator --config /data/curator/curator.yml /data/curator/curator_actions.yml >/dev/null"
    - user: logstash
    - dayweek: 7
    - minute: 01
    - hour: 4

elk_logstash_curator_nginx_cron:
  cron.present:
    - name: "curator --config /data/curator/curator.yml /data/curator/curator_bulk_xpod_actions.yml >/dev/null"
    - user: logstash
    - dayweek: 5
    - minute: 01
    - hour: 12

elk_logstash_curator_xpod_cron:
  cron.present:
    - name: "curator --config /data/curator/curator.yml /data/curator/curator_bulk_nginx_actions.yml >/dev/null"
    - user: logstash
    - dayweek: 6
    - minute: 01
    - hour: 1

#Add metrics collection for hosted elasticcloud
/etc/telegraf/telegraf.d/elasticcloud.conf:
  file.managed:
    - source: salt://monitor/client/telegraf/templates/elastic_cloud.jinja
    - makedirs: True
    - user: telegraf
    - group: telegraf
    - mode: 0644
    - template: jinja
    - defaults:
       elastic_cloud_url: {{ curator_cloud_url }}

/etc/telegraf/telegraf.d/collector_sqs.conf:
  file.managed:
    - source: salt://elk/collector/files/collector_sqs.conf.jinja
    - makedirs: False
    - user: telegraf
    - group: telegraf
    - mode: 0644
    - template: jinja
    - defaults:
        env: {{ env }}
        aws_access_key: {{logstashv2_sqs_key}}
        aws_secret_key: {{logstashv2_sqs_token}}

logstash_curator_cron_path:
  cron.env_present:
    - name: PATH
    - user: logstash
    - value: /usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin
    - require_in:
      - cron: elk_logstash_curator_cron

logstash_curator_log:
  file.managed:
  - name: /data/curator/curator.log
  - user: logstash
  - group: logstash
