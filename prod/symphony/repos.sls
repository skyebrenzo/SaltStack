{% from 'common/env_vars.sls' import env %}

{% set webapps_repo = 'symphony_sbe_' + env %}
{% set webclients_repo = 'symphony_sfe_' + env %}

{% set services_repo = 'symphony_services' %}

