# india offset is off by 30 minutes
{% set region_gmtoffset = {
     'asia-east1': 8,
     'asia-east2': 8,
     'asia-northeast1': 9,
     'asia-northeast2': 9,
     'asia-south1': 5,
     'asia-southeast1': 8,
     'australia-southeast1': 10,
     'europe-north1': 2,
     'europe-west1': 1,
     'europe-west2': 0,
     'europe-west3': 1,
     'europe-west4': 1,
     'europe-west6': 1,
     'northamerica-northeast1': -5,
     'southamerica-east1': -3,
     'us-central1': -6,
     'us-east1': -5,
     'us-east4': -5,
     'us-west1': -8,
     'us-west2': -8,
     'us-east-2': -5,
     'us-east-1': -5,
     'us-west-1': -8,
     'us-west-2': -8,
     'ap-east-1': 8,
     'ap-south-1': 5,
     'ap-northeast-3': 9,
     'ap-northeast-2': 9,
     'ap-southeast-1': 8,
     'ap-southeast-2': 10,
     'ap-northeast-1': 9,
     'ca-central-1': -6,
     'cn-north-1': 8,
     'cn-northwest-1': 8,
     'eu-central-1': 1,
     'eu-west-1': 0,
     'eu-west-2': 0,
     'eu-west-3': 1,
     'eu-north-1': 1,
     'me-south-1': 3,
     'sa-east-1': -3,
     'us-gov-east-1': -5,
     'us-gov-west-1': -8,
   }
%}

{% from 'common/env_vars.sls' import hostname %}
{# HACK AROUND CI #}
{% if hostname.isalnum() %}
{%   set fqdn = hostname %}
{%   set cloud_provider = 'aws' %}
{%   set cloud_region = 'us-east-1' %}
{%   set cloud_availability_zone = 'us-east-1a' %}
{% else %}
{% set fqdn = salt.file.read('/etc/hostname').strip() %}
{% set _cloud_provider = salt.file.read('/sys/class/dmi/id/bios_version').lower().strip() %}
{% set _cloud_provider2 = salt.file.read('/sys/class/dmi/id/bios_vendor').lower().strip() %}
{% if 'amazon' in _cloud_provider or 'amazon' in _cloud_provider2 %}
{%   set cloud_provider = 'aws' %}
{%   set cloud_region = salt.http.query('http://169.254.169.254/2018-09-24/dynamic/instance-identity/document', decode=True, decode_type='json')['dict']['region'] %}
{%   set cloud_availability_zone = salt.http.query('http://169.254.169.254/2018-09-24/dynamic/instance-identity/document', decode=True, decode_type='json')['dict']['availabilityZone'] %}
{% elif 'google' in _cloud_provider %}
{%   set cloud_provider = 'gcp' %}
{%   set cloud_availability_zone = salt.http.query('http://169.254.169.254/computeMetadata/v1/instance/zone', decode=False, header_dict={'Metadata-Flavor': 'Google'})['body'].rsplit('/', 1)[1] %}
{%   set cloud_region = cloud_availability_zone.rsplit('-', 1)[0] %}
{% else %}
{%   set cloud_region = 'error' %}
{%   set cloud_availability_zone = 'error' %}
splunk_uf_install_error_cloud_provider:
  test.exception:
    - message: 'could not determine cloud provider'
    - failhard: true
{% endif %}
{% endif %}

{% if cloud_region=='error' or cloud_availability_zone=='error' %}
splunk_uf_install_error_cloud_region_az:
  test.exception:
    - message: 'could not determine cloud region or az'
    - failhard: true
{% endif %}

{% set gmtoffset = region_gmtoffset[cloud_region] %}

cloud_vars_echo:
  cmd.run:
    - name: |
        echo cloud_provider: {{ cloud_provider }}
        echo cloud_region: {{ cloud_region }}
        echo cloud_availability_zone: {{ cloud_availability_zone }}
        echo fqdn: {{ fqdn }}
        echo gmtoffset: {{ gmtoffset }}
