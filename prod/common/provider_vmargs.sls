{% from 'common/env_vars.sls' import pod_region,pod_config,cloud_provider,storage_cloud_provider,email_cloud_provider %}
#------------------------------------------------------------------------------
# Java VM Args required by Cloud Provider
#
# Doc: see ES-3515
# Exports: provider_vmargs
#
# AWS specific for now.
# -Daws.region: defines where SQS service is running
# -Daws.region.ses: defines where SES service is running
#------------------------------------------------------------------------------

{% set _provider = salt['pillar.get'](pod_config + ':provider') -%}

{% if _provider == 'aws' -%}
{% set _sqs_region = salt['pillar.get'](pod_config + ':provider_services:sqs:region', pod_region) -%}
{% set _ses_region = salt['pillar.get'](pod_config + ':provider_services:ses:region', pod_region) -%}
{% set provider_vmargs = '-Daws.region=' + _sqs_region + ' -Daws.region.ses=' + _ses_region -%}
{% elif cloud_provider  == 'gce' %}
{% set provider_vmargs = '-Dcom.symphony.cloud.storage.provider='+ storage_cloud_provider + ' -Dcom.symphony.cloud.email.provider='+ email_cloud_provider -%}
{% else %}
# Default e-mail provider in the code is AWS, thus we need the region to be set until the code supports simulator e-mail
{% set provider_vmargs = '-Dcom.symphony.cloud.storage.provider=simulator -Daws.region.ses=' + pod_region -%}
{% endif -%}
