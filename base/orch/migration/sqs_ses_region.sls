# sqs_ses_region.sls
# Usage:
# POD_LIST='{pod_names: ["sym-tests1-dev-chat-glb-1","test-sre09-dev-chat-glb-1"]}'
# salt-run state.orch orch.migration.sqs_ses_region pillar="$POD_LIST"

# Note:
# - Can't call file.serialize in orch state, so have to move to individual state salt/<env>/sqs_migration
# - pod_names under pillar needs to serialize at salt 2019

{# Check if this running on the salt master #}
{%- set stype = salt['grains.get']('stype', 'base') %}
{%- if stype == 'salt-master' or 'salt-master' in stype %}

{# Ensure saved-data-dir directory exist for saving deregistered instance ids #}
{%- set saved_data_dir = '/tmp/sqs-ses-migration' %}
{{ saved_data_dir }}:
  file.directory:
    - user: root
    - group: root
    - dir_mode: 755
    - makedirs: True

{%- set master = salt['salt_infra.get_master']() %}
{%- set pod_names = salt['pillar.get']('pod_names', []) %}
{%- if pod_names is string %}
  {%- set pod_names = pod_names.split(',') %}
{%- endif %}
{%- set saltenv = salt['config.get']('env') %}

{# Set aws profile used by the queues #}
{%- set queue_aws_profile = 'symphony-aws-infra' %}

{# Set default filter pattern #}
{%- set ignore_pattern = [
  "-deliveryReceipt-LiveCurrent-deliveryreceipt-keystore",
  "-internalMsg-LiveCurrent-internalmessage-keystore",
  "-internalMsg-LiveCurrent-internalmessage-malwareScanClient",
  "-internalMsg-S2SBEForwarderChannel",
  "-presence-",
  "-maestroMsg-BroadcastEventsProcessor",
  "-maestroMsg-LiveCurrent-maestro-keystore",
  "-maestroMsg-PushedSignalProcessor",
  "-maestroMsg-S2SBEForwarderChannel",
  "-readReceiptMsg-LiveCurrent-readreceipt-keystore",
  "-signal-pubnub"
]|join(',') %}

{# Set backup timestamp #}
{%- set timestamp = None | strftime("%Y%m%d-%H%M%S") | lower  %}

{%- for pod_name in pod_names %}

{# Import original pillar file #}
{%- set pod_pillar_path = '/srv/pillar/{env}/pods/{pod_name}.sls'.format(env=saltenv,pod_name=pod_name) %}
{%- import_yaml pod_pillar_path as json_data  %}

{# Ensure it's AWS pod and extract the sqssns region #}
{%- if 'provider' in json_data[pod_name] and json_data[pod_name]['provider'] =='aws' %}

{# Extract the pod region #}
{%- set pod_region = json_data[pod_name].get('region', 'us-east-1') %}
{# Extract the snssqs region #}
{%- set snssqs_region = json_data[pod_name].get('snssqs:region','us-east-1') %}

{%- if pod_region != snssqs_region %}
{%- set all_grains = salt.saltutil.runner('cache.grains', tgt='G@pod_name:%s'%(pod_name), tgt_type='compound') %}
{%- set minions = all_grains.keys() | list %}
{%- set iplist = [] %}
{%- for minion in minions %}
{%- for value in all_grains[minion].get('stype') if value.startswith('tomcat') %}
{%- set ip = all_grains[minion].get('ipv4') | first %}
{{ iplist.append(ip) or '' }}
{%- endfor %}
{%- endfor %}
{%- set ips_csv = iplist|join(',') %}

{# Extract aws profile used by the pod #}
{%- set pod_aws_profile = json_data[pod_name]['AWS_PROFILE'] %}

{{ pod_name }}_pod_dereg_instances_from_elb:
  cmd.run:
    - name: /sbin/pod-dereg-instances-from-elb -pln {{ pod_name }} -region {{ pod_region }} -profile {{ pod_aws_profile }} -saved-data-dir {{ saved_data_dir }}
    - runas: root
    - failhard: True

# initiate 60 second delay the after elb disconnect from instances
{{ pod_name }}_wait:
  module.run:
    - name: test.sleep
    - length: 60

{{ pod_name }}_check_sqs_draining:
  cmd.run:
    - name: /sbin/sqs-draining-bounded -pln {{ pod_name }} -region {{ snssqs_region }} -profile {{ queue_aws_profile }} -ignore {{ ignore_pattern }} -pod-ips {{ ips_csv }}
    - runas: root
    - failhard: True

{# We need to keep ses region same as old one #}
{%- set provider_services_ses_region = json_data[pod_name].get('provider_services:ses:region',pod_region) %}

{# Since jinja in Salt cannot update directly, we have to make a copy of subtree then merge #}
{%- set testvar = salt['grains'].filter_by(
    json_data,
    base=pod_name,
    merge={
      'email_cloud_provider': 'sendgrid',
      'provider_services': {
        's3': {
          'region': pod_region
        },
        'ses': {
          'region': provider_services_ses_region
        },
        'sqs': {
          'region': pod_region
        }
      },
      'snssqs': {
        'region': pod_region
      }
    })
%}
{%- do json_data[pod_name].update(testvar) %}

{%- set user  = 'centos' %}
{%- set group = 'devops' %}

{{ pod_name }}_backup_pillar:
  file.copy:
    - name: /srv/pillar/{{ saltenv }}/pods/{{ pod_name }}.sls.sqs_migration.{{ timestamp }}
    - source: /srv/pillar/{{ saltenv }}/pods/{{ pod_name }}.sls
    - force: True
    - user: {{ user }}
    - group: {{ group }}
    - mode: 644
    - failhard: True

{{ pod_name }}_update_pillar:
  file.serialize:
    - name: /srv/pillar/{{ saltenv }}/pods/{{ pod_name }}.sls
    - user: {{ user }}
    - group: {{ group }}
    - mode: 644
    - formatter: yaml
    - dataset:
        {{ json_data | yaml(False) | indent(8) }}
    - failhard: True

{%- set client = pod_name.split('-')[0] %}
{%- set target = '{client}-* and G@pod_name:{pod_name}'.format(client=client, pod_name=pod_name) %}

{{pod_name}}_utility_state_refresh:
  salt.state:
    - sls: utility.state.refresh
    - tgt: '{{target}}'
    - tgt_type: compound
    - saltenv: {{saltenv}}

{{pod_name}}_zk_config_gen2_overwrite:
  salt.state:
    - sls:
      - zk.config_gen2
      - zk.config_overwrite
    - tgt: '{{target}}'
    - tgt_type: compound
    - saltenv: {{saltenv}}

{{pod_name}}_tomcat_config:
  salt.state:
    - sls: tomcat.config
    - tgt: '{{target}}'
    - tgt_type: compound
    - saltenv: {{saltenv}}

{{pod_name}}_tomcat_restart:
  salt.state:
    - sls:
      - tomcat.stop
      - tomcat.force_stop
      - tomcat.start
    - tgt: '{{target}}'
    - tgt_type: compound
    - saltenv: {{saltenv}}

{{pod_name}}_xpod_restart_client:
  salt.state:
    - sls: xpod.restart_client
    - tgt: '{{target}}'
    - tgt_type: compound
    - saltenv: {{saltenv}}

{{ pod_name }}_pod_reg_instances_with_elb:
  cmd.run:
    - name: /sbin/pod-reg-instances-with-elb -pln {{ pod_name }} -region {{ pod_region }} -profile {{ pod_aws_profile }} -saved-data-dir {{ saved_data_dir }}
    - runas: root
    - failhard: True

{%- else %}

{{ pod_name }}_sqs_ses_migration_skip:
  cmd.run:
    - name: echo "skipping:"{{ pod_name }}" sqs is already in the same region as the pod"

{%- endif %}

{%- else %}

{{ pod_name }}_not_aws_pod_sqs_ses_migration_skip:
  cmd.run:
    - name: echo "skipping:"{{ pod_name }}" is not an aws pod"

{%- endif %}

{%- endfor %}

{%- else %}

non_salt_master_sqs_ses_migration_skip:
  cmd.run:
    - name: echo "skipping:"" Please run this orch state on the salt master"

{%- endif %}