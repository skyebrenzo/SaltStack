{% from 'common/env_vars.sls' import cloud_provider,env,pod_name,stype,data_nitro %}

{% if cloud_provider == 'gce'  %}
    {% set fs_data_mount = "fs.data_gce" %}
{% elif stype == 'flex' or 'flex' in stype %}
    {% set fs_data_mount = "fs.data" %}
{% elif cloud_provider == 'aws' %}
    {% if data_nitro %}
        {% set fs_data_mount = "fs.data_nitro" %}
    {% else %}
        {% set fs_data_mount = "fs.cryptsetup2" %}
    {% endif %}
{% else %}
    {% set fs_data_mount = "fs.data" %}
{% endif %}

include:
  - {{ fs_data_mount }}
