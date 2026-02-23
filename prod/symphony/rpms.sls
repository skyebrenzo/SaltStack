{% from 'common/env_vars.sls' import env,symphony_vers %}

{# get all webapps list for this symphony version #}
{% if symphony_vers is defined and symphony_vers != '' %}
{% set all_webapps_list = salt['pillar.get']('symphony-chat-' + symphony_vers + ':webapps') %}
{% endif %}

{# use default list to ensure we don't have an empty webapps_list #}
{% set default_webapps_list = salt['pillar.get']('symphony-chat-default' + ':webapps') %}
{% if all_webapps_list is not defined or all_webapps_list|length == 0 %}
{% set all_webapps_list = default_webapps_list %}
{% endif %}

{# get all webclients list for this symphony version #}
{% if symphony_vers is defined and symphony_vers != '' %}
{% set all_webclients_list = salt['pillar.get']('symphony-chat-' + symphony_vers + ':webclients') %}
{% endif %}

{# use default list to ensure we don't have an empty webclients_list #}
{% set default_webclients_list = salt['pillar.get']('symphony-chat-default' + ':webclients') %}
{% if all_webclients_list is not defined or all_webclients_list|length == 0 %}
{% set all_webclients_list = default_webclients_list %}
{% endif %}

{# webapps list in grains overrides all #}
{% set grains_webapps_list = salt['grains.get']('webapps_list', '') %}
{% if grains_webapps_list %}
{% set webapps_list = grains_webapps_list %}
{% else %}
{% set webapps_list = all_webapps_list %}
{% endif %}

{# webclients list in grains overrides all #}
{% set grains_webclients_list = salt['grains.get']('webclients_list', '') %}
{% if grains_webclients_list %}
{% set webclients_list = grains_webapps_list %}
{% else %}
{% set webclients_list = all_webclients_list %}
{% endif %}

{% set webapps_xtra_remove_list = ['mailnotifier', 'integrationadmin'] %}

