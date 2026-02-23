{% from 'common/env_vars.sls' import client_short,env,stype,sroles,os,hostname,domain,allinone,allinone_ha,pod_group,pod_short,pod_type,
                                     pod_name,pod_eid,pod_defaults,pod_instance, pod_logical_region, pod_region, pod_config,cloud_provider,public_pod %}
{% from 'elk/filebeat/inc.sls' import  collector_cluster, input_list,input_list_gz,input_list_json, input_dict_cust %}
{% set user = 'logstash' %}
{% set group = 'logstash' %}


elk_filebeat_config_dp_perms_opt_filebeat:
  file.directory:
    - name: /opt/filebeat
    - user: {{ user }}
    - group: {{ group }}
    - recurse:
      - user
      - group

elk_filebeat_config_dp_perms_data_filebeat:
  file.directory:
    - name: /data/filebeat
    - user: {{ user }}
    - group: {{ group }}
    - makedirs: True
    - recurse:
      - user
      - group
elk_filebeat_config_dp_perms_bin_filebeat:
  file.directory:
    - name: /data/filebeat/bin
    - user: {{ user }}
    - group: {{ group }}
    - makedirs: True
    - recurse:
      - user
      - group

elk_filebeat_config_dp_conf_dir:
  file.directory:
    - name: /data/filebeat/certs
    - mode: 755
    - user: {{ user }}
    - group: {{ group }}

elk_filebeat_config_dp_log_dir:
  file.directory:
    - name: /data/filebeat/log
    - mode: 755
    - user: {{ user }}
    - group: {{ group }}

elk_filebeat_config_inputs_dir:
  file.directory:
    - name: /data/filebeat/inputs.d
    - mode: 755
    - user: {{ user }}
    - group: {{ group }}


elk_filebeat_secure_sys_readable:
  acl.present:
    - name: /var/log/
    - acl_type: user
    - acl_name: logstash
    - recurse: true
    - perms: r

elk_filebeat_secure_salt_readable:
  acl.present:
    - name: /var/log/salt
    - acl_type: group
    - acl_name: logstash
    - recurse: true
    - perms: r

elk_filebeat_config_certs:
  file.recurse:
    - name: /data/filebeat/certs
    - source: salt://_a_binaries/certs/sym_infra_{{env}}_wildcard
    - user: {{ user }}
    - group: {{ group }}
    - dir_mode: 0755
    - file_mode: 0440
    - include_empty: True


{% for domain_id,domain_paths in input_list.iteritems() %}
elk_filebeat_config_{{ domain_id }}_conf:
  file.managed:
    - name: /data/filebeat/inputs.d/{{ domain_id }}.yml
    - source: salt://elk/filebeat/files/inputs.jinja
    - user: {{ user }}
    - group: {{ group }}
    - mode: 0640
    - template: jinja
    - defaults:
        domain_id: {{ domain_id }}
        domain_paths: {{ domain_paths }}
        pod_name: {{pod_name}}
        env: {{ env }}
        region: {{pod_region}}
        cloud_provider: {{ cloud_provider }}
        pod_type: {{pod_type}}
        pod_eid: {{ pod_eid }}

{% endfor %}

elk_filebeat_config_ingest_wrapper:
  file.managed:
    - name: /data/filebeat/bin/log-recovery.sh
    - source: salt://elk/filebeat/files/log-recovery
    - user: {{ user }}
    - group: {{ group }}
    - template: jinja
    - defaults:
        input_list_gz: {{ input_list_gz }}
    - mode: 0755


{% for domain_id_gz,domain_paths_gz in input_list_gz.iteritems() %}

{% if domain_id_gz == "nginx" %}
  {% set path = "proxy-access" %}
{% else %}
  {% set path = domain_id_gz %}
{% endif %}

elk_filebeat_config_ingest_gz:
  file.managed:
    - name: /data/filebeat/bin/gz_over_udp.py
    - source: salt://elk/filebeat/files/gz_over_udp.py
    - user: {{ user }}
    - group: {{ group }}
    - mode: 0755

elk_filebeat_config_{{ domain_id_gz }}_history:
  file.managed:
    - name: /data/filebeat/inputs.d/{{ domain_id_gz }}_gz.yml
    - source: salt://elk/filebeat/files/inputs_gz.jinja
    - user: {{ user }}
    - group: {{ group }}
    - mode: 0640
    - template: jinja
    - defaults:
        domain_id: {{ domain_id_gz }}
        path: {{ path }}
        pod_name: {{pod_name}}
        env: {{ env }}
        region: {{pod_region}}
        cloud_provider: {{ cloud_provider }}
        pod_type: {{pod_type}}
        pod_eid: {{ pod_eid }}

{% endfor %}


{% for domain_id_json,domain_paths_json in input_list_json.iteritems() %}
elk_filebeat_config_{{ domain_id_json }}_conf:
  file.managed:
    - name: /data/filebeat/inputs.d/{{ domain_id_json }}_json.yml
    - source: salt://elk/filebeat/files/inputs_json.jinja
    - user: {{ user }}
    - group: {{ group }}
    - mode: 0640
    - template: jinja
    - defaults:
        domain_id: {{ domain_id_json }}
        domain_paths_json: {{ domain_paths_json }}
        pod_name: {{pod_name}}
        env: {{ env }}
        region: {{pod_region}}
        cloud_provider: {{ cloud_provider }}
        pod_type: {{pod_type}}
        pod_eid: {{ pod_eid }}
        pod_group: {{ pod_group }}
        pod_short: {{pod_short }}
        hostname: {{ hostname }}
        int_count: {{ pod_instance }}
        logical_region: {{ pod_logical_region }}
{% endfor %}

elk_filebeat_config_dp_modules_yml:
  file.recurse:
    - name: /data/filebeat/modules.d/
    - source: salt://elk/filebeat/files/modules
    - user: {{ user }}
    - group: {{ group }}
    - template: jinja
    - defaults:
        collector_cluster: {{ collector_cluster }}


elk_filebeat_config_dp_filebeat_yml:
  file.managed:
    - name: /data/filebeat/filebeat.yml
    - source: salt://elk/filebeat/files/filebeat.jinja
    - user: {{ user }}
    - group: {{ group }}
    - mode: 0644
    - template: jinja
    - defaults:
        collector_cluster: {{ collector_cluster }}


elk_collector_config_dp_filebeat_running:
  cmd.run:
    - name: service filebeat restart

#elk_filebeat_config_run_recovery:
#  cmd.run:
#    - name: '/data/filebeat/bin/log-recovery.sh start > /data/filebeat/bin/report.log 2>&1 &'
