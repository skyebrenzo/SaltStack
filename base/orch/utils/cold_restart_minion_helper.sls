# cold_restart_minion_helper.sls
# Usage:
# MANIFEST='{minion: "sre7-na-uat-chat-glb-3-aeuw1-aha2"}'
# salt-run state.orch orch.utils.cold_restart_minion_helper pillar="$MANIFEST"
#
# Note:
# The reason why not use macro is because we can't specify hard dependencies on chain
# states (salt statement `require`). We need that, especially on hbase case.

{# Check if this running on the salt master #}
{%- set stype = salt['grains.get']('stype', 'base') %}
{%- if stype == 'salt-master' or 'salt-master' in stype %}

{# Check if this running on AWS #}
{%- set _cloud_provider = salt.file.read('/sys/class/dmi/id/bios_version').lower().strip() %}
{%- set _cloud_provider2 = salt.file.read('/sys/class/dmi/id/bios_vendor').lower().strip() %}
{%- if 'amazon' in _cloud_provider or 'amazon' in _cloud_provider2 %}

{%- set master = salt['salt_infra.get_master']() %}
{%- set this_minion = salt['pillar.get']('minion', "") %}
{%- set saltenv = salt['config.get']('env') %}

{# Get minion's grain #}
{%- set m_grain  = salt["saltutil.cmd"](this_minion, "grains.items")[this_minion]['ret'] %}

{# Probe AWS instance id #}
{%- set this_id = m_grain['ec2']['instance_id'] %}

{# Probe AWS instance region #}
{%- set this_region = m_grain['ec2']['region'] %}

{# Probe pod name #}
{%- set pod_name = m_grain['pod_name'] %}

{# Import minion pillar file #}
{%- set pod_pillar_path = '/srv/pillar/'~saltenv~'/pods/'~pod_name~'.sls' %}
{%- import_yaml pod_pillar_path as minion_pillar_data  %}

{# Probe AWS profile #}
{%- set this_profile = minion_pillar_data[pod_name]['AWS_PROFILE'] %}

{%- set suffix =  this_minion.split('-')[-1] %}
{%- set is_aha_all = ( ('aha' in suffix) or ('all' in suffix) ) %}

{%- set stype = m_grain['stype'] %}
{%- set stype_str = stype|join(', ') %}
{%- set is_hz_hbase = ( ('hslave' in stype) or ('hazelcast' in stype) ) %}

{%- set is_nn = ( ('ha_nn1' in minion_pillar_data[pod_name] and this_minion == minion_pillar_data[pod_name]['ha_nn1']) or
                  ('ha_nn2' in minion_pillar_data[pod_name] and this_minion == minion_pillar_data[pod_name]['ha_nn2']) ) %}

{% set gke_migrated = salt['pillar.get'](pod_name + ':gke_migrated', False) %}

{%- if is_aha_all %}
{{this_minion}}_go_aha_all:
  salt.runner:
    - name: state.orchestrate
    - mods: orch.utils._simple_bounce
    - pillar:
        this_minion: "{{this_minion}}"
        saltenv: "{{saltenv}}"
        this_id: "{{this_id}}"
        this_region: "{{this_region}}"
        this_profile: "{{this_profile}}"

{%- elif not is_hz_hbase %}
{{this_minion}}_go_tomcat_nginx_solr_zk_elk:
  salt.runner:
    - name: state.orchestrate
    - mods: orch.utils._simple_bounce
    - pillar:
        this_minion: "{{this_minion}}"
        saltenv: "{{saltenv}}"
        this_id: "{{this_id}}"
        this_region: "{{this_region}}"
        this_profile: "{{this_profile}}"

{%- elif 'hslave' in stype %}
{%- if not is_nn %}
{{this_minion}}_go_hbase_non_nn:
  salt.runner:
    - name: state.orchestrate
    - mods: orch.utils._simple_bounce
    - pillar:
        this_minion: "{{this_minion}}"
        saltenv: "{{saltenv}}"
        this_id: "{{this_id}}"
        this_region: "{{this_region}}"
        this_profile: "{{this_profile}}"

{%- else %}
{{this_minion}}_fsimage_exist:
  salt.state:
    - saltenv: {{saltenv}}
    - sls:
      - hadoop.fsimage_exist
    - tgt: '{{this_minion}}'
    - tgt_type: glob
    - failhard: True

{{pod_name}}_hadoop_hbase_user_exist:
  salt.state:
    - saltenv: {{saltenv}}
    - sls:
      - hadoop.hadoop_hbase_user_exist
    - tgt: 'G@pod_name:{{pod_name}} and G@stype:hmaster'
    - tgt_type: compound
    - failhard: True

{{pod_name}}_hdfs_fsck_n_hbase_hbck:
  salt.state:
    - saltenv: {{saltenv}}
    - sls:
      - hadoop.hdfs_fsck
      - hadoop.hbase_hbck
    - tgt: 'G@pod_name:{{pod_name}} and G@stype:hmaster'
    - tgt_type: compound
    - failhard: True
    - require:
      - salt: {{pod_name}}_hadoop_hbase_user_exist

{{pod_name}}_stop_all_tomcat:
  salt.state:
    - saltenv: {{saltenv}}
    - sls:
      - monitor.datadog.downtime_minion_1h
      - tomcat.stop
      - tomcat.force_stop
    - tgt: 'G@pod_name:{{pod_name}} and G@stype:tomcat'
    - tgt_type: compound
    - failhard: True
    - require:
      - salt: {{this_minion}}_fsimage_exist
      - salt: {{pod_name}}_hdfs_fsck_n_hbase_hbck

{{pod_name}}_hbase_hadoop_stop:
  salt.state:
    - saltenv: {{saltenv}}
    - tgt: 'G@pod_name:{{pod_name}} and G@stype:hslave'
    - tgt_type: compound
    - sls:
      - hadoop.hbase_stop_node
      - hadoop.hadoop_stop_node
    - failhard: True
    - require:
      - salt: {{pod_name}}_stop_all_tomcat

{{this_minion}}_go_hbase_nn_bounce:
  salt.runner:
    - name: state.orchestrate
    - mods: orch.utils._simple_bounce
    - pillar:
        this_minion: "{{this_minion}}"
        saltenv: "{{saltenv}}"
        this_id: "{{this_id}}"
        this_region: "{{this_region}}"
        this_profile: "{{this_profile}}"
    - require:
      - salt: {{pod_name}}_hbase_hadoop_stop

{{pod_name}}_hbase_hadoop_start:
  salt.state:
    - saltenv: {{saltenv}}
    - tgt: 'G@pod_name:{{pod_name}} and G@stype:hslave'
    - tgt_type: compound
    - sls:
      - hadoop.hadoop_start_node
      - hadoop.hbase_start_node
    - require:
      - salt: {{this_minion}}_go_hbase_nn_bounce

{{pod_name}}_start_all_tomcat:
  salt.state:
    - saltenv: {{saltenv}}
    - sls:
{% if not gke_migrated %}
      - tomcat.start
{% endif %}
      - monitor.datadog.downtime_minion_cancel
    - tgt: 'G@pod_name:{{pod_name}} and G@stype:tomcat'
    - tgt_type: compound
    - require:
      - salt: {{pod_name}}_hbase_hadoop_start

{%- endif %}
{%- elif 'hazelcast' in stype %}

{# In cluster pod, we can't differentiate between hazelcast and tomcat. They're both hosted under tomcat. #}
{# For stype, app nodes consist tomcat, whereas hzc nodes consist both tomcat and hazelcast. #}
{{pod_name}}_stop_all_tomcat:
  salt.state:
    - saltenv: {{saltenv}}
    - sls:
      - monitor.datadog.downtime_minion_1h
      - tomcat.stop
      - tomcat.force_stop
    - tgt: 'G@pod_name:{{pod_name}} and G@stype:tomcat'
    - tgt_type: compound

{{this_minion}}_hz_node_bounce:
  salt.runner:
    - name: state.orchestrate
    - mods: orch.utils._simple_bounce
    - pillar:
        this_minion: "{{this_minion}}"
        saltenv: "{{saltenv}}"
        this_id: "{{this_id}}"
        this_region: "{{this_region}}"
        this_profile: "{{this_profile}}"

{% if not gke_migrated %}
{{pod_name}}_start_all_hazelcast:
  salt.state:
    - saltenv: {{saltenv}}
    - sls:
      - tomcat.start
    - tgt: 'G@pod_name:{{pod_name}} and G@stype:tomcat and G@stype:hazelcast'
    - tgt_type: compound
{% endif %}

{{pod_name}}_start_all_tomcat:
  salt.state:
    - saltenv: {{saltenv}}
    - sls:
{% if not gke_migrated %}
      - tomcat.start
{% endif %}
      - monitor.datadog.downtime_minion_cancel
    - tgt: 'G@pod_name:{{pod_name}} and G@stype:tomcat'
    - tgt_type: compound

{%- else %}
{{this_minion}}_go_unsupported:
  cmd.run:
    - runas: root
    - names:
      - echo "go_no_bounce"

{%- endif %}

{%- else %}

{{this_minion}}_non_aws_skip:
  cmd.run:
    - name: echo "skipping:"" This orch state is AWS only."

{%- endif %} # cloud_provider = 'aws'

{%- else %}

{{this_minion}}_non_salt_master_restart_minion_skip:
  cmd.run:
    - name: echo "skipping:"" Please run this orch state on the salt master"

{%- endif %} # stype == 'salt-master'
